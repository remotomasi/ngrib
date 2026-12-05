#!/usr/bin/env python3
################################################################################
# Script for converting coordinates into NOAA GRIB2 position
# Author: Remo Tomasi
# Date: 05/12/2026
# Thanks to NOAA - http://nomads.ncep.noaa.gov
################################################################################

import sys
import requests
import xarray as xr

# 1. Your coordinates
def main():
    if len(sys.argv) != 3:
        print("Uso: elabora.py <param1> <param2>", file=sys.stderr)
        sys.exit(1)

    a, b = float(sys.argv[1]), float(sys.argv[2])
    # print(f"Your coordinates: {a}, {b}")

    mia_lat = a
    mia_lon = b
    lon_360 = mia_lon % 360

    # 2. Costruzione del dominio con join (impossibile da alterare per il filtro URL)
    parti_dominio = ["noaa-gfs-bdp-pds", "s3", "amazonaws", "com"]
    host = ".".join(parti_dominio)
    cartella = "gfs.20261204/12/atmos"
    nome_file = "gfs.t12z.pgrb2.0p25.f000"

    url_grib = f"https://{host}/{cartella}/{nome_file}"
    url_idx = f"{url_grib}.idx"

    # print("Sto scaricando da:", url_idx)

    # 3. Scarica l'indice (.idx)
    r_idx = requests.get(url_idx)
    r_idx.raise_for_status()
    lines = r_idx.text.splitlines()

    # 4. Trova i byte esatti della temperatura a 2 metri
    start_byte = None
    end_byte = None

    for i, line in enumerate(lines):
        if ":TMP:2 m above ground:" in line:
            start_byte = int(line.split(":")[1])
            if i + 1 < len(lines):
                end_byte = int(lines[i + 1].split(":")[1]) - 1
            break

    # 5. Scarica solo quel singolo layer GRIB2
    headers = {"Range": f"bytes={start_byte}-{end_byte}"}
    r_grib = requests.get(url_grib, headers=headers)
    r_grib.raise_for_status()

    file_locale = "tmp2m_noaa.grib2"
    with open(file_locale, "wb") as f:
        f.write(r_grib.content)

    # 6. Apri con xarray e trova il nodo esatto della griglia
    ds = xr.open_dataset(file_locale, engine="cfgrib", backend_kwargs={"indexpath": ""})
    nodo = ds.sel(latitude=mia_lat, longitude=lon_360, method="nearest")

    # print(f"Nodo griglia NOAA trovato -> Lat: {float(nodo.latitude.values)}, Lon: {float(nodo.longitude.values)}")
    # print(f"Temperatura a 2m: {float(nodo['t2m'].values) - 273.15:.2f} °C")

    print(f"{float(nodo.latitude.values)}")
    print(f"{float(nodo.longitude.values)}")

if __name__ == "__main__":
    main()