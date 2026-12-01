# OSM ilçe sınırlarından sadeleştirilmiş harita verisi üretir (ODbL, © OpenStreetMap katkıcıları).
import json, math, sys
src, out_json, out_png = sys.argv[1], sys.argv[2], sys.argv[3]
d = json.load(open(src))
NAME2ID = {
 'Adalar':'adalar','Arnavutköy':'arnavutkoy','Ataşehir':'atasehir','Avcılar':'avcilar','Bahçelievler':'bahcelievler',
 'Bakırköy':'bakirkoy','Bayrampaşa':'bayrampasa','Bağcılar':'bagcilar','Başakşehir':'basaksehir','Beykoz':'beykoz',
 'Beylikdüzü':'beylikduzu','Beyoğlu':'beyoglu','Beşiktaş':'besiktas','Büyükçekmece':'buyukcekmece','Esenler':'esenler',
 'Esenyurt':'esenyurt','Eyüpsultan':'eyupsultan','Fatih':'fatih','Gaziosmanpaşa':'gaziosmanpasa','Güngören':'gungoren',
 'Kadıköy':'kadikoy','Kartal':'kartal','Kâğıthane':'kagithane','Küçükçekmece':'kucukcekmece','Maltepe':'maltepe',
 'Pendik':'pendik','Sancaktepe':'sancaktepe','Sarıyer':'sariyer','Silivri':'silivri','Sultanbeyli':'sultanbeyli',
 'Sultangazi':'sultangazi','Tuzla':'tuzla','Zeytinburnu':'zeytinburnu','Çatalca':'catalca','Çekmeköy':'cekmekoy',
 'Ümraniye':'umraniye','Üsküdar':'uskudar','Şile':'sile','Şişli':'sisli'}

def rings(rel):
    ways = [[(p['lon'], p['lat']) for p in m['geometry']] for m in rel['members']
            if m.get('type') == 'way' and m.get('role') in ('outer', '') and m.get('geometry')]
    out = []
    while ways:
        ring = ways.pop(0)
        changed = True
        while changed and ring[0] != ring[-1]:
            changed = False
            for i, w in enumerate(ways):
                if w[0] == ring[-1]: ring += w[1:]
                elif w[-1] == ring[-1]: ring += w[::-1][1:]
                elif w[-1] == ring[0]: ring = w[:-1] + ring
                elif w[0] == ring[0]: ring = w[::-1][:-1] + ring
                else: continue
                ways.pop(i); changed = True; break
        if len(ring) > 3: out.append(ring)
    return out

def dp(pts, eps):
    if len(pts) < 3: return pts
    a, b = pts[0], pts[-1]
    dx, dy = b[0]-a[0], b[1]-a[1]
    L = math.hypot(dx, dy) or 1e-12
    idx, dmax = 0, 0
    for i in range(1, len(pts)-1):
        p = pts[i]
        dist = abs(dy*p[0] - dx*p[1] + b[0]*a[1] - b[1]*a[0]) / L
        if dist > dmax: idx, dmax = i, dist
    if dmax > eps:
        return dp(pts[:idx+1], eps)[:-1] + dp(pts[idx:], eps)
    return [a, b]

lat0 = 41.05
k = math.cos(math.radians(lat0))
geo = {}
for e in d['elements']:
    name = e['tags'].get('name')
    if name not in NAME2ID: continue
    rs = []
    for r in rings(e):
        pr = [(lon*k, lat) for lon, lat in r]
        # Kapalı halka: başlangıca en uzak noktadan ikiye bölüp sadeleştir.
        far = max(range(len(pr)), key=lambda i: (pr[i][0]-pr[0][0])**2 + (pr[i][1]-pr[0][1])**2)
        s = dp(pr[:far+1], 0.00025)[:-1] + dp(pr[far:], 0.00025)
        if len(s) >= 4: rs.append(s)
    geo[NAME2ID[name]] = rs
xs = [p[0] for rs in geo.values() for r in rs for p in r]; ys = [p[1] for rs in geo.values() for r in rs for p in r]
minx, maxx, miny, maxy = min(xs), max(xs), min(ys), max(ys)
W = maxx - minx; H = maxy - miny
def norm(p): return [round((p[0]-minx)/W, 4), round((maxy-p[1])/W, 4)]  # y aşağı; ölçek W ile (en/boy korunur)
def area_centroid(r):
    A=cx=cy=0
    for i in range(len(r)-1):
        x0,y0=r[i]; x1,y1=r[i+1]; c=x0*y1-x1*y0; A+=c; cx+=(x0+x1)*c; cy+=(y0+y1)*c
    if abs(A)<1e-12: return r[0], 0
    return (cx/(3*A), cy/(3*A)), abs(A/2)
out = {"_note": "İlçe sınırları © OpenStreetMap katkıcıları, ODbL 1.0 (openstreetmap.org/copyright). Sadeleştirilmiş; oyun gösterimi içindir. Ajan 0.",
       "aspect": round(H/W, 4), "districts": {}}
for i, rs in geo.items():
    nrs = [[norm(p) for p in r] for r in rs]
    best = max((area_centroid(r) for r in rs), key=lambda t: t[1])[0]
    out["districts"][i] = {"rings": nrs, "label": norm(best)}
json.dump(out, open(out_json, 'w'), separators=(',', ':'))
print("districts", len(out["districts"]), "points", sum(len(r) for v in out["districts"].values() for r in v["rings"]), "aspect", out["aspect"])
from PIL import Image, ImageDraw
S = 1600; img = Image.new('RGB', (S, int(S*out['aspect'])+10), (30,31,34)); dr = ImageDraw.Draw(img)
for i, v in out["districts"].items():
    for r in v["rings"]:
        dr.polygon([(x*S, y*S) for x, y in r], fill=(169,116,79), outline=(255,194,14))
    lx, ly = v["label"]; dr.text((lx*S-20, ly*S-5), i[:8], fill=(244,241,234))
img.save(out_png)
