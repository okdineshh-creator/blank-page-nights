# Finds round frames whose line has square corners (Roblox draws those with spikes). Usage: python3 joints.py <folder with pictures' data>
import collections, glob, json, os, sys

bad, where = collections.Counter(), collections.defaultdict(set)


def value(thing, name, otherwise):
    looks = thing.get('p') or {}
    return looks.get(name, otherwise) if isinstance(looks, dict) else otherwise


def walk(thing, page, path):
    children = thing.get('k') or []
    corners = [c for c in children if c.get('c') == 'UICorner']
    for child in children:
        if child.get('c') == 'UIStroke' and corners and value(child, 'LineJoinMode', 'Round') == 'Miter':
            share, units = value(corners[0], 'CornerRadius', [0, 8])
            if share * min(thing.get('w') or 50, thing.get('h') or 50) + units > 1.5:
                name = '/'.join(path[-3:] + [thing.get('n', '?')])
                bad[name] += 1
                where[name].add(page)
        walk(child, page, path + [thing.get('n', '?')])


files = sorted(glob.glob(os.path.join(sys.argv[1], '*.json')))
for file in files:
    for frame in json.load(open(file))['frames']:
        for layer in frame:
            walk(layer, os.path.basename(file), [])
print(len(files), 'pictures,', len(bad), 'round frames with square lines')
for name, count in bad.most_common(20):
    print(count, name, sorted(where[name])[:3])
