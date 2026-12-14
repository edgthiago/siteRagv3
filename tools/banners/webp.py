# Converte tools/banners/saida/*.png (960x400) em assets/eventos/<slug>.webp (960x400) e <slug>-640.webp.
# bg-<modo>.png vai para assets/battleground/<modo>.webp.
import glob, os
from PIL import Image
raiz = os.path.dirname(os.path.abspath(__file__))
dest = os.path.join(raiz, '..', '..', 'assets', 'eventos')
os.makedirs(dest, exist_ok=True)
for f in sorted(glob.glob(os.path.join(raiz, 'saida', '*.png'))):
    slug = os.path.basename(f)[:-4]
    pasta = dest
    if slug.startswith('bg-'):  # banners da Battleground: assets/battleground/<modo>.webp
        slug, pasta = slug[3:], os.path.join(dest, '..', 'battleground')
        os.makedirs(pasta, exist_ok=True)
    elif slug.startswith('dl-'):  # banners do Download: assets/download/<nome>.webp
        slug, pasta = slug[3:], os.path.join(dest, '..', 'download')
        os.makedirs(pasta, exist_ok=True)
    elif slug.startswith('wiki-'):  # banners da Wiki: assets/wiki/<guia>.webp
        slug, pasta = slug[5:], os.path.join(dest, '..', 'wiki')
        os.makedirs(pasta, exist_ok=True)
    im = Image.open(f).convert('RGB')
    im.save(os.path.join(pasta, slug + '.webp'), 'WEBP', quality=82, method=6)
    im.resize((640, 267), Image.LANCZOS).save(os.path.join(pasta, slug + '-640.webp'), 'WEBP', quality=80, method=6)
    print(slug)
