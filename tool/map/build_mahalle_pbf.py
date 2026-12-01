# OSM .pbf'den mahalle (admin_level=8) sınırlarını çıkarıp ilçe başına harita dosyası yazar.
# Veri © OpenStreetMap katkıcıları, ODbL 1.0. İlçe haritasıyla (build_map.py) aynı normalize düzlem.
# Kullanım: python3 build_mahalle_pbf.py <Istanbul.osm.pbf> <ilçe osm.json> <assets/config>
import json, math, os, sys
import osmium

pbf, osm_json, out_dir = sys.argv[1], sys.argv[2], sys.argv[3]
here = os.path.dirname(os.path.abspath(__file__))
code = open(os.path.join(here, 'build_map.py')).read().split('lat0 = 41.05')[0]
ns = {}; argv = sys.argv; sys.argv = ['x', osm_json, os.devnull, os.devnull]; exec(code, ns); sys.argv = argv
NAME2ID, rings, dp = ns['NAME2ID'], ns['rings'], ns['dp']

d = json.load(open(osm_json))
lat0 = 41.05; k = math.cos(math.radians(lat0))
districts = {}
xs = []; ys = []
for e in d['elements']:
    did = NAME2ID.get(e['tags'].get('name'))
    rs = rings(e)
    for r in rs:
        for lon, lat in r: xs.append(lon*k); ys.append(lat)
    if did: districts[did] = rs
minx, maxx, maxy = min(xs), max(xs), max(ys); W = maxx - minx
def norm(p): return [round((p[0]-minx)/W, 5), round((maxy-p[1])/W, 5)]

def inside(pt, ring):
    x, y = pt; c = False
    for i in range(len(ring)-1):
        x0, y0 = ring[i]; x1, y1 = ring[i+1]
        if (y0 > y) != (y1 > y) and x < (x1-x0)*(y-y0)/(y1-y0) + x0: c = not c
    return c
def district_of(lonlat):
    for did, rs in districts.items():
        if any(inside(lonlat, r) for r in rs): return did
    return None
def simplify(pr, eps):
    if len(pr) < 4: return pr
    far = max(range(len(pr)), key=lambda i: (pr[i][0]-pr[0][0])**2 + (pr[i][1]-pr[0][1])**2)
    return dp(pr[:far+1], eps)[:-1] + dp(pr[far:], eps)
def centroid(r):
    A=cx=cy=0
    for i in range(len(r)-1):
        x0,y0=r[i]; x1,y1=r[i+1]; c=x0*y1-x1*y0; A+=c; cx+=(x0+x1)*c; cy+=(y0+y1)*c
    if abs(A) < 1e-14: return r[0], 0
    return (cx/(3*A), cy/(3*A)), abs(A/2)
def clean(name):
    for suf in (' Mahallesi', ' Mah.', ' mahallesi'):
        if name.endswith(suf): return name[:-len(suf)]
    return name

class H(osmium.SimpleHandler):
    def __init__(self):
        super().__init__(); self.items = []
    def area(self, a):
        t = a.tags
        if t.get('boundary') != 'administrative' or t.get('admin_level') != '8' or a.from_way(): return
        name = t.get('name')
        if not name: return
        rs = []
        for outer in a.outer_rings():
            rs.append([(n.lon, n.lat) for n in outer])
        if rs: self.items.append((name, rs))

h = H(); h.apply_file(pbf, locations=True)
by_d = {}
for name, rs in h.items:
    proj = [[(lon*k, lat) for lon, lat in r] for r in rs]
    (cx, cy), _ = max((centroid(r) for r in proj), key=lambda t: t[1])
    did = district_of((cx/k, cy))
    if not did: continue
    out_rs = []
    for r in proj:
        s = simplify(r, 0.00025)
        if len(s) >= 4: out_rs.append([norm(p) for p in s])
    if not out_rs: continue
    nm = clean(name)
    by_d.setdefault(did, {})[nm] = {"rings": out_rs, "label": norm((cx, cy))}
os.makedirs(os.path.join(out_dir, 'mahalle'), exist_ok=True)
total = 0
for did, nb in by_d.items():
    json.dump({"_note": "Mahalle sınırları © OpenStreetMap katkıcıları, ODbL 1.0. Ajan 0.", "neighborhoods": nb},
              open(os.path.join(out_dir, 'mahalle', did + '.json'), 'w'), ensure_ascii=False, separators=(',', ':'))
    total += len(nb)
p = os.path.join(out_dir, 'istanbul.json'); city = json.load(open(p))
for dist in city['districts']:
    if dist['id'] in by_d and len(by_d[dist['id']]) >= 3: dist['neighborhoods'] = sorted(by_d[dist['id']])
json.dump(city, open(p, 'w'), ensure_ascii=False, indent=1); open(p, 'a').write('\n')
print('ilçe', len(by_d), 'mahalle', total)
print({k: len(v) for k, v in sorted(by_d.items())})
