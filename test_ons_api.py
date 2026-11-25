import requests

url = "https://services1.arcgis.com/ESMARspQHYMw9BZ9/arcgis/rest/services/ONS_Postcode_Directory_%28August_2026%29_%28Hosted_Table%29/FeatureServer/0/query"

postcodes = [
    "CA11AA",
    "AB101AB",
    "AL13JE"
]

postcode_list = ", ".join(
    f"'{postcode}'"
    for postcode in postcodes
)

where = f"REPLACE(pcds, ' ', '') IN ({postcode_list})"

params = {
    "where": where,
    "outFields": "pcds,ctry26cd,rgn26cd,lad26cd,itl25cd,lat,long",
    "returnGeometry": "false",
    "f": "json"
}

response = requests.get(url, params=params, timeout=30)
response.raise_for_status()

data = response.json()

for feature in data.get("features", []):
    print(feature["attributes"])