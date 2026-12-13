#!/usr/bin/env python3
"""Genera `codelists/istat_bes_indicatori.csv` (codice → dominio, nome, unità, fonte).

Fonte: tavole ufficiali "Bes dei territori" — zip ISTAT con
`Indicatori_per_provincia_sesso_ed.{EDITION}.xlsx` (foglio unico, formato lungo).
Le etichette sono quelle che ISTAT usa nel file dati: **non** il raggruppamento
del foglio `Metadati`, che classifica per blocco tematico (es. `12SER002`
"Bambini che hanno usufruito dei servizi comunali per l'infanzia" è sotto
*Istruzione e formazione*, non sotto *Qualità dei servizi* come suggerirebbe
il prefisso del codice).

Uso (offline, non pipeline — richiede pandas+openpyxl):

    python scripts/build_codelist.py --out ../../codelists/istat_bes_indicatori.csv

Quando ISTAT pubblica una nuova edizione: cambiare `EDITION`/`URL`, rigenerare
e rivedere il diff (indicatori aggiunti/rimossi, unità cambiate).
"""

from __future__ import annotations

import argparse
import io
import sys
import urllib.request
import zipfile
from pathlib import Path

import pandas as pd

EDITION = "2025"
URL = f"https://www.istat.it/wp-content/uploads/2025/06/Bes_dei_territori_edizione_{EDITION}.zip"
SHEET_FILE = f"Indicatori_per_provincia_sesso_ed.{EDITION}.xlsx"

# Etichetta dominio nel file dati → codice dominio BES (stesso schema dello SDMX).
DOMINI = {
    "Salute": "BES_01",
    "Istruzione e formazione": "BES_02",
    "Lavoro e conciliazione dei tempi di vita": "BES_03",
    "Benessere economico": "BES_04",
    "Relazioni sociali": "BES_05",
    "Politica e istituzioni": "BES_06",
    "Sicurezza": "BES_07",
    "Benessere soggettivo": "BES_08",
    "Paesaggio e patrimonio culturale": "BES_09",
    "Ambiente": "BES_10",
    "Innovazione, ricerca e creatività": "BES_11",
    "Qualità dei servizi": "BES_12",
}

COLUMNS = ["codice", "dominio_codice", "dominio", "indicatore", "unita_misura", "fonte"]


def download_zip(url: str) -> bytes:
    with urllib.request.urlopen(url, timeout=120) as response:
        return response.read()


def build(zip_bytes: bytes) -> pd.DataFrame:
    with zipfile.ZipFile(io.BytesIO(zip_bytes)) as archive:
        name = next(n for n in archive.namelist() if n.endswith(SHEET_FILE))
        sheet = archive.read(name)

    df = pd.read_excel(io.BytesIO(sheet), dtype=str)
    df = df.rename(
        columns={
            "DOMINIO": "dominio",
            "CODICE": "codice",
            "INDICATORE": "indicatore",
            "UNITA_MISURA": "unita_misura",
            "FONTE": "fonte",
        }
    )

    unknown = sorted(set(df["dominio"].dropna()) - set(DOMINI))
    if unknown:
        raise SystemExit(f"dominio non mappato: {unknown}")

    out = (
        df[["codice", "dominio", "indicatore", "unita_misura", "fonte"]]
        .drop_duplicates()
        .sort_values(["dominio", "codice"])
        .reset_index(drop=True)
    )
    out.insert(1, "dominio_codice", out["dominio"].map(DOMINI))

    # Un codice deve avere una sola riga: nome, unità e fonte sono attributi.
    dup = out[out.duplicated("codice", keep=False)]
    if not dup.empty:
        raise SystemExit(f"codici con attributi multipli:\n{dup.to_string()}")

    return out[COLUMNS]


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", required=True, help="path CSV di output")
    parser.add_argument("--zip", help="zip locale (altrimenti scarica da ISTAT)")
    args = parser.parse_args(argv)

    payload = Path(args.zip).read_bytes() if args.zip else download_zip(URL)
    frame = build(payload)

    out_path = Path(args.out)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    frame.to_csv(out_path, index=False, encoding="utf-8")
    print(f"{out_path}: {len(frame)} indicatori ({frame['dominio'].nunique()} domini)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
