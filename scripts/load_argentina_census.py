import os
import sys
import zipfile
import xml.etree.ElementTree as ET
import mysql.connector

def normalize_text(text):
    if not text:
        return ""
    # Normalize common irregularities
    text = text.strip()
    if "Tierra del Fuego" in text:
        return "Tierra del Fuego, Antártida e Islas del Atlántico Sur"
    if "Ciudad Aut" in text:
        return "Ciudad Autónoma de Buenos Aires"
    return text

def parse_census_xlsx(xlsx_path):
    print(f"Reading census data from {xlsx_path}...")
    if not os.path.exists(xlsx_path):
        raise FileNotFoundError(f"File not found: {xlsx_path}")

    with zipfile.ZipFile(xlsx_path, 'r') as z:
        shared_strings = []
        if 'xl/sharedStrings.xml' in z.namelist():
            tree = ET.fromstring(z.read('xl/sharedStrings.xml'))
            ns = {'s': 'http://schemas.openxmlformats.org/spreadsheetml/2006/main'}
            for si in tree.findall('.//s:si', ns):
                text = ''.join([t.text for t in si.findall('.//s:t', ns) if t.text])
                shared_strings.append(text)

        sh = ET.fromstring(z.read('xl/worksheets/sheet2.xml'))
        ns = {'s': 'http://schemas.openxmlformats.org/spreadsheetml/2006/main'}
        rows = list(sh.findall('.//s:row', ns))

        records = []
        # Header starts around row 4, data from row 6 (index 4)
        for r in rows[4:]:
            cols = {}
            for c in r.findall('s:c', ns):
                coord = c.attrib.get('r')
                col_letter = ''.join([ch for ch in coord if ch.isalpha()])
                t = c.attrib.get('t')
                v = c.find('s:v', ns)
                val = v.text if v is not None else None
                if t == 's' and val is not None:
                    val = shared_strings[int(val)]
                cols[col_letter] = val

            prov = cols.get('B')
            codgl = cols.get('C')
            loc = cols.get('E')
            viv = cols.get('F')
            pob = cols.get('G')

            if not codgl or codgl.strip().lower() == 'total' or not loc or not prov:
                continue

            codgl_clean = codgl.strip()
            prov_clean = normalize_text(prov)
            loc_clean = loc.strip()
            
            # Clean integers
            try:
                pob_int = int(str(pob).replace('.', '').strip()) if pob else 0
            except ValueError:
                pob_int = 0
                
            try:
                viv_int = int(str(viv).replace('.', '').strip()) if viv else 0
            except ValueError:
                viv_int = 0

            records.append({
                'codgl': codgl_clean,
                'province_name': prov_clean,
                'city_name': loc_clean,
                'total_population': pob_int,
                'housing_units': viv_int,
                'approval_threshold': 0.05
            })

    print(f"Parsed {len(records)} official localities from INDEC Census 2022.")
    return records

def load_into_mysql(records):
    ports = [3307, 3306]
    conn = None
    for port in ports:
        try:
            print(f"Attempting MySQL connection on port {port}...")
            conn = mysql.connector.connect(
                host="localhost",
                user="root",
                password="admin123",
                database="civicworks",
                port=port,
                charset="utf8mb4",
                use_unicode=True
            )
            print(f"Connected to MySQL on port {port} successfully.")
            break
        except Exception as e:
            print(f"Failed on port {port}: {e}")

    if not conn:
        raise ConnectionError("Could not connect to MySQL on ports 3307 or 3306.")

    cursor = conn.cursor()

    # Ensure table exists before querying or clearing
    cursor.execute('''
    CREATE TABLE IF NOT EXISTS locality_demographics (
        codgl VARCHAR(50) PRIMARY KEY,
        province_name VARCHAR(100),
        city_name VARCHAR(255),
        total_population INT,
        housing_units INT,
        approval_threshold DOUBLE DEFAULT 0.05
    );
    ''')
    conn.commit()

    # Clear old dummy records where province_name was placeholder 'Argentina'
    print("Cleaning up old dummy placeholder records...")
    cursor.execute("DELETE FROM locality_demographics WHERE province_name = 'Argentina'")
    conn.commit()

    print("Updating locality_demographics table with real INDEC data...")
    sql = """
    INSERT INTO locality_demographics (codgl, province_name, city_name, total_population, housing_units, approval_threshold)
    VALUES (%s, %s, %s, %s, %s, %s)
    ON DUPLICATE KEY UPDATE
        province_name = VALUES(province_name),
        city_name = VALUES(city_name),
        total_population = VALUES(total_population),
        housing_units = VALUES(housing_units),
        approval_threshold = VALUES(approval_threshold)
    """

    data_tuples = [
        (
            r['codgl'],
            r['province_name'],
            r['city_name'],
            r['total_population'],
            r['housing_units'],
            r['approval_threshold']
        )
        for r in records
    ]

    cursor.executemany(sql, data_tuples)
    conn.commit()

    # Verify counts and distinct provinces
    cursor.execute("SELECT COUNT(*), COUNT(DISTINCT province_name) FROM locality_demographics")
    total_count, prov_count = cursor.fetchone()
    print(f"\n[OK] Loaded {total_count} records across {prov_count} Argentine Provinces/Jurisdictions.")

    cursor.execute("SELECT DISTINCT province_name, COUNT(*) FROM locality_demographics GROUP BY province_name ORDER BY province_name")
    print("\nProvinces & Locality count in Database:")
    for row in cursor.fetchall():
        print(f"  - {row[0]}: {row[1]} localidades")

    cursor.close()
    conn.close()

if __name__ == "__main__":
    xlsx = "census_lookup.xlsx"
    if len(sys.argv) > 1:
        xlsx = sys.argv[1]
    recs = parse_census_xlsx(xlsx)
    load_into_mysql(recs)
