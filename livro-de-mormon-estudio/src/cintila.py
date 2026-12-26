"""Mede a cintilação: segunda diferença do brilho médio de uma região, quadro a quadro."""
import subprocess as sp, sys
v, a, b = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
W, H = 90, 160
d = sp.check_output(['ffmpeg', '-loglevel', 'error', '-i', v, '-vf', f'select=between(n\\,{a}\\,{b}),scale={W}:{H}:flags=area', '-fps_mode', 'passthrough', '-pix_fmt', 'gray', '-f', 'rawvideo', '-'])
f = [d[i:i + W * H] for i in range(0, len(d), W * H)]
def reg(im, x0, x1, y0, y1):
    return sum(im[y * W + x] for y in range(y0, y1) for x in range(x0, x1)) / ((x1 - x0) * (y1 - y0))
for nome, r in [('base', (25, 65, 110, 135)), ('meio', (25, 65, 70, 100)), ('tudo', (0, W, 0, H))]:
    s = [reg(im, *r) for im in f]
    sd = [abs(s[i + 1] - 2 * s[i] + s[i - 1]) for i in range(1, len(s) - 1)]
    print(nome, 'média %.1f  segunda diferença média %.2f  máxima %.2f (quadro %d)' % (sum(s) / len(s), sum(sd) / len(sd), max(sd), a + 1 + sd.index(max(sd))))
