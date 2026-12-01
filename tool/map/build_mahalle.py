# OSM mahalle sınırlarından ilçe başına harita dosyası üretir (ODbL, © OpenStreetMap katkıcıları).
# Kullanım: python3 -I build_mahalle.py <ilçe osm.json> <mahalle klasörü (rel_id.json)> <assets/config>
# İlçe haritasıyla (build_map.py) aynı normalize düzlem kullanılır.
import json, math, os, sys, importlib.util
here = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location('bm_helpers', os.path.join(here, 'build_map.py'))
src, mah_dir, out_dir = sys.argv[1], sys.argv[2], sys.argv[3]

# build_map.py'den halka birleştirme ve sadeleştirme fonksiyonlarını al (yan etkisiz).
code = open(os.path.join(here, 'build_map.py')).read().split('lat0 = 41.05')[0]
ns = {}
sys_argv = sys.argv
sys.argv = ['x', src, os.devnull, os.devnull]
exec(code, ns)
sys.argv = sys_argv
NAME2ID, rings, dp = ns['NAME2ID'], ns['rings'], ns['dp']

d = json.load(open(src))
lat0 = 41.05; k = math.cos(math.radians(lat0))
xs = []; ys = []
for e in d['elements']:
    for r in rings(e):
        for lon, lat in r: xs.append(lon*k); ys.append(lat)
minx, maxx, maxy = min(xs), max(xs), max(ys); W = maxx - minx
def norm(p): return [round((p[0]-minx)/W, 5), round((maxy-p[1])/W, 5)]
def simplify(pr, eps):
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
rel2id = {e['id']: NAME2ID.get(e['tags'].get('name')) for e in d['elements']}
os.makedirs(os.path.join(out_dir, 'mahalle'), exist_ok=True)
names_by_district = {}
total = 0
for fn in sorted(os.listdir(mah_dir)):
    rid = int(fn.split('.')[0]); did = rel2id.get(rid)
    if not did: continue
    m = json.load(open(os.path.join(mah_dir, fn)))
    out = {}
    for e in m.get('elements', []):
        name = e.get('tags', {}).get('name')
        if not name: continue
        rs = []
        for r in rings(e):
            pr = [(lon*k, lat) for lon, lat in r]
            s = simplify(pr, 0.00025)
            if len(s) >= 4: rs.append(s)
        if not rs: continue
        best = max((centroid(r) for r in rs), key=lambda t: t[1])[0]
        out[clean(name)] = {"rings": [[norm(p) for p in r] for r in rs], "label": norm(best)}
    if out:
        json.dump({"_note": "Mahalle sınırları © OpenStreetMap katkıcıları, ODbL 1.0. Ajan 0.",
                   "neighborhoods": out}, open(os.path.join(out_dir, 'mahalle', did + '.json'), 'w'),
                  ensure_ascii=False, separators=(',', ':'))
        names_by_district[did] = sorted(out)
        total += len(out)
# istanbul.json mahalle listelerini gerçek listeyle güncelle (veri olan ilçelerde)
p = os.path.join(out_dir, 'istanbul.json'); city = json.load(open(p))
for dist in city['districts']:
    if dist['id'] in names_by_district: dist['neighborhoods'] = names_by_district[dist['id']]
json.dump(city, open(p, 'w'), ensure_ascii=False, indent=1); open(p, 'a').write('\n')
print('districts', len(names_by_district), 'neighborhoods', total)
