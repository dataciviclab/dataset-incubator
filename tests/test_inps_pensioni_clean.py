"""Regressione #984: mojibake «contabilitÃ  separata» nella fonte INPS.

Il CSV della fonte e' UTF-8 valido ma con la "à" codificata due volte
(U+00C3 U+00A0). Il clean del candidate deve restituire il testo corretto,
senza residui di Ã o Â, su entrambe le colonne colpite (gestione, tgestio).
"""

from __future__ import annotations

from pathlib import Path

import pytest

duckdb = pytest.importorskip("duckdb")

CLEAN_SQL = (
    Path(__file__).resolve().parents[1] / "candidates" / "inps-pensioni" / "sql" / "clean.sql"
)
MOJIBAKE = "Ã "  # "à" codificata due volte, come nella fonte


def _run_clean(rows: list[tuple]) -> list[tuple]:
    from toolkit.clean.sql_execute import _load_standard_macros

    con = duckdb.connect()
    _load_standard_macros(con, logger=None)
    con.execute(
        """
        create table raw_input (
            "Anno_decorrenza" varchar, "Trimestrale" varchar, "SESSO" varchar,
            "classe_eta" varchar, "classe_importo" varchar, "area_geografica" varchar,
            "gestione" varchar, "tgestio" varchar, "Categoria" varchar,
            "Regione" varchar, "Numero_pensioni" varchar
        )
        """
    )
    con.executemany("insert into raw_input values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)", rows)
    sql = CLEAN_SQL.read_text(encoding="utf-8").rstrip().rstrip(";")
    return con.execute(f"select gestione, tipo_gestione from ({sql})").fetchall()


@pytest.mark.regression
def test_clean_ripristina_la_a_accentata_della_fonte() -> None:
    rows = [
        (
            "2024",
            "I trimestre",
            "F",
            "65-69",
            "1000-1499",
            "Nord",
            f"Gestioni a contabilit{MOJIBAKE} separata",
            f"FPLD comprese le gestioni a contabilit{MOJIBAKE} separata",
            "Vecchiaia",
            "Lombardia",
            "10",
        ),
        (
            "2024",
            "II trimestre",
            "M",
            "70-74",
            "500-999",
            "Sud",
            f"FPLD escluse le gestioni a contabilit{MOJIBAKE} separata",
            "Dipendenti privati",
            "Anzianita",
            "Puglia",
            "5",
        ),
    ]
    out = _run_clean(rows)
    assert out == [
        ("Gestioni a contabilità separata", "FPLD comprese le gestioni a contabilità separata"),
        ("FPLD escluse le gestioni a contabilità separata", "Dipendenti privati"),
    ]
    for value in (v for row in out for v in row):
        assert "Ã" not in value and "Â" not in value
