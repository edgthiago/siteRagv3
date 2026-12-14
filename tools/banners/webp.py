# Converte tools/banners/saida/*.png (960x400) em assets/eventos/<slug>.webp (960x400) e <slug>-640.webp.
import glob, os
from PIL import Image
raiz = os.path.dirname(os.path.abspath(__file__))
dest = os.path.join(raiz, '..', '..', 'assets', 'eventos')
os.makedirs(dest, exist_ok=True)
for f in sorted(glob.glob(os.path.join(raiz, 'saida', '*.png'))):
    slug = os.path.basename(f)[:-4]
    im = Image.open(f).convert('RGB')
    im.save(os.path.join(dest, slug + '.webp'), 'WEBP', quality=82, method=6)
    im.resize((640, 267), Image.LANCZOS).save(os.path.join(dest, slug + '-640.webp'), 'WEBP', quality=80, method=6)
    print(slug)
