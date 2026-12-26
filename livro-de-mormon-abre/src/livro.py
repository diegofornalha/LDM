# Teste de movimento: o Livro de Mórmon se abre e a primeira história sobe das páginas.
# Blender 4.5, Eevee. Uso (ver README.md):
#   Blender -b --factory-startup --python src/livro.py -- --largura 540 --saida <pasta> [--quadros 0,60] [--ini 0 --fim 239 --passo 1] [--amostras 32]
# Tudo é gerado aqui: geometria, materiais, textura das páginas, luz, câmera e animação. Sementes fixas.

import bpy, bmesh, math, random, sys, os
from mathutils import Vector

# ───────────────────────── argumentos
def ler_args():
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    o = dict(largura=540, saida="", quadros="", ini=0, fim=269, passo=1, amostras=32, borrao=0, vista="Standard", sombra=0.004, deitado=0)
    i = 0
    while i < len(a):
        k = a[i].lstrip("-")
        o[k] = type(o[k])(a[i + 1]) if not isinstance(o[k], str) else a[i + 1]
        i += 2
    return o
ARGS = ler_args()

# ───────────────────────── medidas do livro (unidades de cena)
W, D, T = 2.0, 2.8, 0.44        # largura de uma capa, altura da capa (eixo Y), espessura do livro fechado
CT = 0.035                      # espessura da capa
MARG = 0.07                     # quanto a capa passa das folhas
WP = W - 0.09                   # largura da folha
HS = T / 2 - CT                 # altura de cada metade do miolo
PIVO = Vector((0, 0, T / 2))    # eixo da dobra (paralelo a Y)
ZP = T / 2                      # altura da superfície das páginas com o livro aberto

def h_pag(x):                   # perfil da página: afunda perto da dobra
    return CT + HS * (1 - 0.42 * math.exp(-x / 0.14))

# ───────────────────────── tempos (quadros a 30 qps)
FPS = 30
ABRE0, ABRE1 = 44, 92
FOLHAS = [(82, 106), (89, 113), (96, 120)]
SOBE = 122                      # a história começa a subir (depois da última folha pousar)
FIM = 269
CEU_FORCA = 1.35                # brilho do pano de fundo (material só de emissão)
CALOR = 70                      # energia da luz quente que substitui a de dentro do livro depois que a história sobe
RUMO = 18                       # graus que o navio fica virado em relação à página

# ───────────────────────── utilidades
def limpar():
    bpy.ops.wm.read_factory_settings(use_empty=True)

def fcurvas(dono):
    ad = dono.animation_data
    if not ad or not ad.action:
        return []
    act = ad.action
    try:
        return list(act.fcurves)
    except Exception:
        out = []
        for layer in act.layers:
            for strip in layer.strips:
                for bag in strip.channelbags:
                    out += list(bag.fcurves)
        return out

def chave(dono, caminho, quadro, valor=None, indice=-1, interp=None, easing=None, volta=None):
    if valor is not None:
        if indice >= 0:
            v = getattr(dono, caminho); v[indice] = valor
        else:
            setattr(dono, caminho, valor)
    dono.keyframe_insert(data_path=caminho, frame=quadro, index=indice)
    if interp:
        for fc in fcurvas(dono):
            if fc.data_path == caminho and (indice < 0 or fc.array_index == indice):
                antes = [kp for kp in fc.keyframe_points if kp.co.x < quadro - 0.5]
                if antes:
                    kp = max(antes, key=lambda k: k.co.x)
                    kp.interpolation = interp
                    if easing: kp.easing = easing
                    if volta is not None: kp.back = volta

def seno(dono, caminho, indice, amplitude, periodo, fase=0.0):
    """Oscilação somada à curva já existente (precisa de ao menos uma chave)."""
    for fc in fcurvas(dono):
        if fc.data_path == caminho and fc.array_index == indice:
            m = fc.modifiers.new(type='FNGENERATOR')
            m.function_type = 'SIN'; m.amplitude = amplitude
            m.phase_multiplier = 2 * math.pi / periodo; m.phase_offset = fase
            m.use_additive = True

def material(nome, cor, rug=0.6, metal=0.0, emissao=0.0, cor_emissao=None):
    m = bpy.data.materials.new(nome); m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*cor, 1)
    b.inputs["Roughness"].default_value = rug
    b.inputs["Metallic"].default_value = metal
    if emissao:
        b.inputs["Emission Color"].default_value = (*(cor_emissao or cor), 1)
        b.inputs["Emission Strength"].default_value = emissao
    return m

def novo_obj(nome, malha, mats=(), pai=None, suave=False):
    o = bpy.data.objects.new(nome, malha)
    bpy.context.scene.collection.objects.link(o)
    for m in mats: malha.materials.append(m)
    if suave:
        for p in malha.polygons: p.use_smooth = True
    if pai: o.parent = pai
    return o

def malha_de(nome, verts, faces, mat_idx=None):
    me = bpy.data.meshes.new(nome); me.from_pydata(verts, [], faces); me.update()
    if mat_idx:
        for p, i in zip(me.polygons, mat_idx): p.material_index = i
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
    return me

def caixa(nome, tam, pos, mat, pai=None, chanfro=0.0):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts: v.co = Vector((v.co.x * tam[0], v.co.y * tam[1], v.co.z * tam[2]))
    if chanfro: bmesh.ops.bevel(bm, geom=list(bm.edges), offset=chanfro, segments=3, affect='EDGES')
    me = bpy.data.meshes.new(nome); bm.to_mesh(me); bm.free()
    o = novo_obj(nome, me, [mat], pai, suave=bool(chanfro)); o.location = pos
    return o

def cilindro(nome, r, comp, pos, mat, eixo='Z', pai=None, seg=20, r2=None):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=r, radius2=r if r2 is None else r2, depth=comp)
    me = bpy.data.meshes.new(nome); bm.to_mesh(me); bm.free()
    o = novo_obj(nome, me, [mat], pai, suave=True); o.location = pos
    if eixo == 'Y': o.rotation_euler = (math.pi / 2, 0, 0)
    if eixo == 'X': o.rotation_euler = (0, math.pi / 2, 0)
    return o

def esfera(nome, r, pos, mat, pai=None, esc=(1, 1, 1)):
    bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=20, v_segments=12, radius=r)
    me = bpy.data.meshes.new(nome); bm.to_mesh(me); bm.free()
    o = novo_obj(nome, me, [mat], pai, suave=True); o.location = pos; o.scale = esc
    return o

def vazio(nome, pos=(0, 0, 0), pai=None):
    o = bpy.data.objects.new(nome, None); bpy.context.scene.collection.objects.link(o)
    o.location = pos; o.parent = pai
    return o

def recorte(nome, xs, topo, mats, cap=0.0, esp=0.014, pai=None):
    """Folha recortada em pé no plano XZ: base em z=0, borda de cima dada por topo(x). cap>0 pinta a faixa de cima."""
    verts, faces, idx = [], [], []
    for x in xs:
        t = topo(x)
        verts += [(x, 0, 0), (x, 0, max(t - cap, 0.0)), (x, 0, t)]
    for i in range(len(xs) - 1):
        a, b = 3 * i, 3 * i + 3
        faces.append((a, b, b + 1, a + 1)); idx.append(0)
        if cap:
            faces.append((a + 1, b + 1, b + 2, a + 2)); idx.append(1)
    o = novo_obj(nome, malha_de(nome, verts, faces, idx), mats, pai)
    s = o.modifiers.new("esp", 'SOLIDIFY'); s.thickness = esp; s.offset = 0
    return o

# ───────────────────────── materiais
def textura_pagina():
    """Página em duas colunas com 'linhas de texto' (traços aleatórios, semente fixa)."""
    import numpy as np
    w, hh = 512, 724
    rng = random.Random(7)
    img = np.empty((hh, w, 4), dtype=np.float32)
    img[:, :, 0], img[:, :, 1], img[:, :, 2], img[:, :, 3] = 0.80, 0.75, 0.62, 1.0
    tinta = np.array([0.16, 0.13, 0.11])
    def traco(x0, x1, y, alt=3, forca=0.75):
        img[y:y + alt, x0:x1, :3] = img[y:y + alt, x0:x1, :3] * (1 - forca) + tinta * forca
    traco(180, 332, hh - 52, 5, 0.8)                           # cabeçalho
    for col in (0, 1):
        cx0 = 44 + col * 224; cx1 = cx0 + 200
        y = hh - 84
        while y > 50:
            x = cx0 + (14 if rng.random() < 0.16 else 0)
            fim = cx1 - (rng.randint(30, 110) if rng.random() < 0.14 else 0)
            while x < fim - 8:
                l = rng.randint(9, 34)
                traco(x, min(x + l, fim), y)
                x += l + 6
            y -= 11
    im = bpy.data.images.new("pagina", w, hh)
    im.pixels = img[::1].ravel().tolist(); im.pack()
    return im

def criar_materiais():
    M = {}
    capa = material("capa", (0.016, 0.045, 0.16), rug=0.56)
    nt = capa.node_tree; b = nt.nodes["Principled BSDF"]
    ruido = nt.nodes.new("ShaderNodeTexNoise"); ruido.inputs["Scale"].default_value = 260
    ruido.inputs["Detail"].default_value = 6
    relevo = nt.nodes.new("ShaderNodeBump"); relevo.inputs["Strength"].default_value = 0.22
    nt.links.new(ruido.outputs["Fac"], relevo.inputs["Height"]); nt.links.new(relevo.outputs["Normal"], b.inputs["Normal"])
    M["capa"] = capa
    M["ouro"] = material("ouro", (1.0, 0.72, 0.28), rug=0.26, metal=0.9, emissao=0.22, cor_emissao=(1.0, 0.62, 0.18))

    pag = material("pagina", (0.9, 0.85, 0.72), rug=0.85)
    nt = pag.node_tree; b = nt.nodes["Principled BSDF"]
    tex = nt.nodes.new("ShaderNodeTexImage"); tex.image = textura_pagina()
    nt.links.new(tex.outputs["Color"], b.inputs["Base Color"])
    M["pagina"] = pag

    borda = material("borda", (0.86, 0.79, 0.62), rug=0.8)
    nt = borda.node_tree; b = nt.nodes["Principled BSDF"]
    co = nt.nodes.new("ShaderNodeTexCoord")
    onda = nt.nodes.new("ShaderNodeTexWave"); onda.bands_direction = 'Z'; onda.inputs["Scale"].default_value = 90
    onda.inputs["Distortion"].default_value = 0.6
    rampa = nt.nodes.new("ShaderNodeValToRGB")
    rampa.color_ramp.elements[0].color = (0.62, 0.54, 0.38, 1); rampa.color_ramp.elements[1].color = (0.93, 0.88, 0.74, 1)
    nt.links.new(co.outputs["Object"], onda.inputs["Vector"]); nt.links.new(onda.outputs["Fac"], rampa.inputs["Fac"])
    nt.links.new(rampa.outputs["Color"], b.inputs["Base Color"])
    M["borda"] = borda

    mesa = material("mesa", (0.2, 0.1, 0.05), rug=0.5)
    nt = mesa.node_tree; b = nt.nodes["Principled BSDF"]
    co = nt.nodes.new("ShaderNodeTexCoord")
    mp = nt.nodes.new("ShaderNodeMapping"); mp.inputs["Scale"].default_value = (0.5, 7.0, 1.0)
    ru = nt.nodes.new("ShaderNodeTexNoise"); ru.inputs["Scale"].default_value = 5.0; ru.inputs["Detail"].default_value = 9
    ru.inputs["Distortion"].default_value = 1.4
    rampa = nt.nodes.new("ShaderNodeValToRGB")
    rampa.color_ramp.elements[0].position = 0.25; rampa.color_ramp.elements[0].color = (0.055, 0.026, 0.013, 1)
    rampa.color_ramp.elements[1].position = 0.8; rampa.color_ramp.elements[1].color = (0.17, 0.085, 0.04, 1)
    nt.links.new(co.outputs["Object"], mp.inputs["Vector"]); nt.links.new(mp.outputs["Vector"], ru.inputs["Vector"])
    nt.links.new(ru.outputs["Fac"], rampa.inputs["Fac"]); nt.links.new(rampa.outputs["Color"], b.inputs["Base Color"])
    M["mesa"] = mesa

    # história do navio
    M["mar1"] = material("mar1", (0.02, 0.26, 0.36), rug=0.7)
    M["mar2"] = material("mar2", (0.03, 0.36, 0.45), rug=0.7)
    M["mar3"] = material("mar3", (0.07, 0.47, 0.53), rug=0.7)
    M["espuma"] = material("espuma", (0.93, 0.96, 0.94), rug=0.8)
    M["casco"] = material("casco", (0.26, 0.12, 0.05), rug=0.6)
    M["conves"] = material("conves", (0.62, 0.42, 0.22), rug=0.7)
    M["madeira"] = material("madeira", (0.42, 0.24, 0.11), rug=0.6)
    M["vela"] = material("vela", (0.96, 0.9, 0.76), rug=0.85, emissao=0.06)
    M["faixa"] = material("faixa", (0.72, 0.2, 0.12), rug=0.85)
    M["pele"] = material("pele", (0.72, 0.5, 0.36), rug=0.7)
    M["cabelo"] = material("cabelo", (0.1, 0.07, 0.05), rug=0.8)
    for n, c in (("tun1", (0.82, 0.74, 0.58)), ("tun2", (0.55, 0.2, 0.16)), ("tun3", (0.2, 0.36, 0.5)), ("tun4", (0.3, 0.42, 0.24))):
        M[n] = material(n, c, rug=0.85)
    M["sol"] = material("sol", (1.0, 0.5, 0.1), rug=0.6, emissao=0.8, cor_emissao=(1.0, 0.45, 0.06))
    M["nuvem"] = material("nuvem", (0.98, 0.95, 0.9), rug=0.9, emissao=0.08)
    M["terra"] = material("terra", (0.2, 0.42, 0.2), rug=0.85)
    M["terra2"] = material("terra2", (0.13, 0.31, 0.17), rug=0.85)
    M["areia"] = material("areia", (0.86, 0.72, 0.46), rug=0.9)
    M["po"] = material("po", (1.0, 0.8, 0.4), emissao=9.0, cor_emissao=(1.0, 0.72, 0.28))

    ceu = material("ceu", (0.5, 0.6, 0.8), rug=0.9)
    nt = ceu.node_tree; b = nt.nodes["Principled BSDF"]
    co = nt.nodes.new("ShaderNodeTexCoord"); sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    mr = nt.nodes.new("ShaderNodeMapRange"); mr.inputs["From Min"].default_value = 0.2; mr.inputs["From Max"].default_value = 3.0
    rampa = nt.nodes.new("ShaderNodeValToRGB")
    e = rampa.color_ramp.elements
    e[0].position = 0.0; e[0].color = (1.0, 0.5, 0.2, 1)
    e[1].position = 1.0; e[1].color = (0.03, 0.13, 0.38, 1)
    m1 = e.new(0.3); m1.color = (0.98, 0.66, 0.42, 1)
    m2 = e.new(0.6); m2.color = (0.2, 0.46, 0.72, 1)
    nt.links.new(co.outputs["Object"], sep.inputs["Vector"]); nt.links.new(sep.outputs["Z"], mr.inputs["Value"])
    nt.links.new(mr.outputs["Result"], rampa.inputs["Fac"])
    # só emissão: o pano de fundo não recebe luz nem sombra da cena, então nada que passe na frente muda o brilho dele
    em = nt.nodes.new("ShaderNodeEmission"); em.inputs["Strength"].default_value = CEU_FORCA
    nt.links.new(rampa.outputs["Color"], em.inputs["Color"])
    nt.links.new(em.outputs["Emission"], nt.nodes["Material Output"].inputs["Surface"])
    nt.nodes.remove(b)
    M["ceu"] = ceu
    return M

# ───────────────────────── o livro
def miolo(nome, virado, M, pai=None):
    """Metade do miolo. virado=False: metade direita, parada. True: metade esquerda, na pose de livro fechado."""
    nx = 26
    xs = [WP * (i / nx) ** 1.7 for i in range(nx + 1)]
    y0, y1 = MARG, D - MARG
    bm = bmesh.new(); uv = bm.loops.layers.uv.new()
    linhas = []
    for x in xs:
        zb, zs = CT, h_pag(x)
        if virado: zb, zs = T - CT, T - h_pag(x)
        linhas.append([bm.verts.new((x, y0, zb)), bm.verts.new((x, y1, zb)), bm.verts.new((x, y0, zs)), bm.verts.new((x, y1, zs))])
    for i in range(nx):
        a, b = linhas[i], linhas[i + 1]
        f = bm.faces.new((a[2], b[2], b[3], a[3])); f.material_index = 0
        for lp in f.loops:
            u = lp.vert.co.x / WP
            lp[uv].uv = ((1 - u) if virado else u, (lp.vert.co.y - y0) / (y1 - y0))
        for q in ((a[0], a[1], b[1], b[0]), (a[0], b[0], b[2], a[2]), (a[1], a[3], b[3], b[1])):
            f = bm.faces.new(q); f.material_index = 1
            for lp in f.loops: lp[uv].uv = (0.01, 0.01)
    for r in (linhas[-1], linhas[0]):
        f = bm.faces.new((r[0], r[1], r[3], r[2])); f.material_index = 1
        for lp in f.loops: lp[uv].uv = (0.01, 0.01)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(nome); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = (p.material_index == 0)
    return novo_obj(nome, me, [M["pagina"], M["borda"]], pai)

def texto(nome, corpo, tam, pos, mat, fonte, pai=None, larg_max=None, esp=0.006, espaco=1.0):
    cu = bpy.data.curves.new(nome, 'FONT'); cu.body = corpo; cu.font = fonte; cu.size = tam
    cu.align_x = 'CENTER'; cu.extrude = esp; cu.space_character = espaco
    o = novo_obj(nome, cu, [mat], pai); o.location = pos
    bpy.context.view_layer.update()
    if larg_max and o.dimensions.x > larg_max:
        k = larg_max / o.dimensions.x; o.scale = (k, k, 1)
    return o

def criar_livro(M):
    # metade direita: contracapa + miolo, paradas
    caixa("contracapa", (W, D, CT), (W / 2, D / 2, CT / 2), M["capa"], chanfro=0.008)
    miolo("miolo_dir", False, M)

    # metade esquerda: construída na pose fechada, filha do eixo da dobra
    eixo = vazio("eixo_dobra", PIVO)
    def p(v): return Vector(v) - PIVO
    caixa("capa", (W, D, CT), p((W / 2, D / 2, T - CT / 2)), M["capa"], pai=eixo, chanfro=0.008)
    m = miolo("miolo_esq", True, M, pai=eixo); m.location = -PIVO

    serif = bpy.data.fonts.load("/System/Library/Fonts/Supplemental/Georgia Bold.ttf")
    zt = T + 0.001
    texto("t1", "O LIVRO DE", 0.2, p((W / 2, 1.93, zt)), M["ouro"], serif, eixo, 1.45, espaco=1.12)
    texto("t2", "MÓRMON", 0.36, p((W / 2, 1.48, zt)), M["ouro"], serif, eixo, 1.5, espaco=1.06)
    caixa("filete", (0.72, 0.012, 0.006), p((W / 2, 1.31, zt + 0.003)), M["ouro"], pai=eixo)
    texto("t3", "OUTRO TESTAMENTO", 0.085, p((W / 2, 1.1, zt)), M["ouro"], serif, eixo, 1.3, espaco=1.25)
    texto("t4", "DE JESUS CRISTO", 0.085, p((W / 2, 0.95, zt)), M["ouro"], serif, eixo, 1.3, espaco=1.25)
    r, e = 0.13, 0.012
    for nome, tam, pos in (("m_b", (W - 2 * r, e, 0.006), (W / 2, r, zt + 0.003)), ("m_c", (W - 2 * r, e, 0.006), (W / 2, D - r, zt + 0.003)),
                           ("m_e", (e, D - 2 * r, 0.006), (r, D / 2, zt + 0.003)), ("m_d", (e, D - 2 * r, 0.006), (W - r, D / 2, zt + 0.003))):
        caixa(nome, tam, p(pos), M["ouro"], pai=eixo)

    # lombada: ripas num arco em volta do eixo; cada uma gira uma fração do giro da capa
    n, R = 16, T / 2 - CT / 2
    ripas = []
    for k in range(n):
        phi = math.pi * (k + 0.5) / n                 # 0 = topo, pi = base, passando pelo lado -x
        e = vazio(f"ripa_eixo{k}", PIVO)
        e.rotation_euler = (0, -(phi - math.pi / 2), 0)
        caixa(f"ripa{k}", (CT, D, math.pi * (T / 2) / n * 1.5), (-R, D / 2, 0), M["capa"], pai=e)
        ripas.append((e, phi))

    # animação da abertura (giro negativo em Y = sobe e tomba para a esquerda)
    for q, ang in ((ABRE0, 0.0), (ABRE1, -math.pi)):
        chave(eixo, "rotation_euler", q, ang, 1)
        for e, phi in ripas:
            chave(e, "rotation_euler", q, -(phi - math.pi / 2) + (1 - phi / math.pi) * ang, 1)

    # folhas que viram depois de aberto
    nx = 22
    for j, (q0, q1) in enumerate(FOLHAS):
        verts, faces, uvs = [], [], []
        for i in range(nx + 1):
            x = WP * i / nx
            verts += [(x, MARG, 0), (x, D - MARG, 0)]
        for i in range(nx):
            faces.append((2 * i, 2 * i + 2, 2 * i + 3, 2 * i + 1))
        me = bpy.data.meshes.new(f"folha{j}"); me.from_pydata(verts, [], faces); me.update()
        ul = me.uv_layers.new()
        for lp in me.loops:
            v = me.vertices[lp.vertex_index].co
            ul.data[lp.index].uv = (v.x / WP, (v.y - MARG) / (D - 2 * MARG))
        o = novo_obj(f"folha{j}", me, [M["pagina"]], suave=True)
        o.location = (0, 0, h_pag(0) + 0.004 * (len(FOLHAS) - j))
        o.shape_key_add(name="Basis")
        kc = o.shape_key_add(name="perfil"); kc.slider_min = -1
        ku = o.shape_key_add(name="curva")
        for vi, v in enumerate(me.vertices):
            kc.data[vi].co = (v.co.x, v.co.y, h_pag(v.co.x) - h_pag(0))
            ku.data[vi].co = (v.co.x * (1 - 0.1 * (v.co.x / WP) ** 2), v.co.y, -0.42 * (v.co.x / WP) ** 2)
        chave(o, "rotation_euler", q0, 0.0, 1); chave(o, "rotation_euler", q1, -math.pi, 1)
        chave(kc, "value", q0, 1.0); chave(kc, "value", q1, -1.0)
        chave(ku, "value", q0, 0.0); chave(ku, "value", (q0 + q1) // 2, 1.0); chave(ku, "value", q1, 0.0)
    return eixo

# ───────────────────────── história 1: o navio de Néfi (1 Néfi 17–18)
def casco(M, pai):
    L, B, DP = 1.6, 0.24, 0.30
    ns, na = 30, 12
    verts, faces, idx = [], [], []
    for i in range(ns + 1):
        u = 2 * i / ns - 1
        br = B * ((1 - u ** 2) ** 0.8 if u > 0 else (1 - (-u) ** 3.2) ** 0.55)
        br = max(br, 0.004)
        topo = 0.1 * u * u + 0.07 * max(u, 0) ** 3
        dp = DP * (1 - 0.55 * abs(u) ** 3)
        for j in range(na + 1):
            a = math.pi * j / na
            verts.append((u * L / 2 + 0.1 * max(u, 0) ** 2 * (1 - math.sin(a)), br * math.cos(a), topo - dp * math.sin(a) ** 0.72))
    n1 = na + 1
    for i in range(ns):
        for j in range(na):
            a = i * n1 + j
            faces.append((a, a + 1, a + n1 + 1, a + n1)); idx.append(2 if j in (0, na - 1) else 0)   # friso junto à borda
        faces.append((i * n1, (i + 1) * n1, (i + 1) * n1 + na, i * n1 + na)); idx.append(1)   # convés
    return novo_obj("casco", malha_de("casco", verts, faces, idx), [M["casco"], M["conves"], M["vela"]], pai, suave=True)

AQUI = os.path.dirname(os.path.abspath(__file__))
PE_X, PE_Y = 0.383, 0.033        # onde o personagem pisa dentro do recorte (fração da largura; fração da altura a partir de baixo)

def recorte_personagem(nome, pos, alt, pai, giro=0.0):
    """Personagem da série (PNG com transparência em src/elenco/) como recorte de papel em pé, de frente para a câmera."""
    larg = alt * 820 / 1040
    x0, x1, z0, z1 = -PE_X * larg, (1 - PE_X) * larg, -PE_Y * alt, (1 - PE_Y) * alt
    me = bpy.data.meshes.new(nome); me.from_pydata([(x0, 0, z0), (x1, 0, z0), (x1, 0, z1), (x0, 0, z1)], [], [(0, 1, 2, 3)]); me.update()
    ul = me.uv_layers.new()
    for lp, uv in zip(me.loops, ((0, 0), (1, 0), (1, 1), (0, 1))): ul.data[lp.index].uv = uv
    m = bpy.data.materials.new("rec_" + nome); m.use_nodes = True
    nt = m.node_tree; b = nt.nodes["Principled BSDF"]
    tex = nt.nodes.new("ShaderNodeTexImage"); tex.image = bpy.data.images.load(os.path.join(AQUI, "elenco", nome + ".png")); tex.extension = 'CLIP'
    nt.links.new(tex.outputs["Color"], b.inputs["Base Color"]); nt.links.new(tex.outputs["Alpha"], b.inputs["Alpha"])
    nt.links.new(tex.outputs["Color"], b.inputs["Emission Color"]); b.inputs["Emission Strength"].default_value = 0.32
    b.inputs["Roughness"].default_value = 0.9
    for attr, val in (("surface_render_method", 'DITHERED'), ("use_transparent_shadow", True)):
        try: setattr(m, attr, val)
        except Exception: pass
    o = novo_obj(nome, me, [m], pai); o.location = pos; o.rotation_euler = (0, 0, giro)
    return o

def criar_navio(M, cena):
    nav = vazio("navio", (-0.25, 1.42, ZP + 0.5), cena)
    nav.rotation_euler = (0, 0, math.radians(-RUMO))
    casco(M, nav)
    cilindro("mastro", 0.022, 1.36, (0.05, 0, 0.68), M["madeira"], pai=nav, seg=12)
    pano = vazio("pano", (0.05, 0, 0), nav); pano.rotation_euler = (0, 0, math.radians(-34))   # vela braceada
    cilindro("verga1", 0.016, 0.92, (0.02, 0, 1.25), M["madeira"], 'Y', pano, 10)
    cilindro("verga2", 0.014, 0.86, (0.02, 0, 0.57), M["madeira"], 'Y', pano, 10)   # acima das cabeças (a mais alta vai a 0,52)
    g = cilindro("gurupes", 0.014, 0.32, (0.87, 0, 0.2), M["madeira"], 'X', nav, 10); g.rotation_euler = (0, math.radians(68), 0)
    # vela quadrada, enfunada para a proa
    nx, nz, larg, z0, z1 = 12, 10, 0.84, 0.59, 1.23
    verts, faces, idx = [], [], []
    for i in range(nx + 1):
        for j in range(nz + 1):
            s, t = i / nx, j / nz
            y = larg * (s - 0.5) * (1 - 0.06 * math.sin(math.pi * t))
            x = 0.04 + 0.17 * math.sin(math.pi * s) ** 0.8 * math.sin(math.pi * t) ** 0.6
            verts.append((x, y, z0 + (z1 - z0) * t))
    for i in range(nx):
        for j in range(nz):
            a = i * (nz + 1) + j
            faces.append((a, a + nz + 1, a + nz + 2, a + 1)); idx.append(1 if i in (3, 8) else 0)
    novo_obj("vela", malha_de("vela", verts, faces, idx), [M["vela"], M["faixa"]], pano, suave=True)
    # flâmula
    novo_obj("flamula", malha_de("flamula", [(0.05, 0, 1.35), (0.05, 0, 1.27), (-0.2, 0, 1.31)], [(0, 1, 2)]), [M["faixa"]], nav)
    # a família de Leí (personagens da série; quem está a bordo e onde é ilustrativo)
    def conves(x): u = x / 0.8; return 0.1 * u * u + 0.07 * max(u, 0) ** 3
    de_frente = math.radians(RUMO)                     # desfaz o giro do navio: o recorte encara a câmera
    for nome, x, y, alt in (("lei", -0.66, 0.05, 0.41), ("saria", -0.42, -0.03, 0.39), ("sam", -0.2, 0.06, 0.37),
                            ("lama", 0.18, -0.04, 0.4), ("lemuel", 0.41, 0.06, 0.4), ("nefi", 0.65, -0.02, 0.43)):
        recorte_personagem(nome, (x, y, conves(x) + 0.004), alt, nav, de_frente)
    return nav

def criar_historia_navio(M):
    cena = vazio("historia_navio")
    q = SOBE
    AB = -4.0                                   # altura "debaixo da mesa" de onde as peças sobem

    # pano de fundo: céu de amanhecer com topo em arco
    larg, alt, r = 3.6, 3.0, 1.3
    def topo_ceu(x):
        d = abs(x) - (larg / 2 - r)
        return alt if d <= 0 else alt - r + math.sqrt(max(r * r - d * d, 0))
    xs = [-larg / 2 + larg * i / 80 for i in range(81)]
    fundo = recorte("ceu", xs, topo_ceu, [M["ceu"]], pai=cena)
    fundo.location = (0, 2.5, ZP)
    chave(fundo, "location", q, ZP + AB, 2); chave(fundo, "location", q + 32, ZP, 2, 'CUBIC', 'EASE_OUT')

    sol = cilindro("sol", 0.44, 0.02, (0.95, 2.46, ZP + 1.25), M["sol"], 'Y', cena, 48)
    chave(sol, "location", q + 30, ZP - 0.6, 2); chave(sol, "location", q + 80, ZP + 1.25, 2)

    rng = random.Random(3)
    for k, (cx, cz, s) in enumerate(((-0.95, 2.25, 1.0), (0.35, 2.62, 0.75), (-1.3, 1.5, 0.55))):
        nu = vazio(f"nuvem{k}", (cx, -0.06, cz), fundo)
        for dx, rr in ((-0.2, 0.13), (0.0, 0.19), (0.22, 0.15), (0.4, 0.1)):
            cilindro(f"nuvem{k}_{dx}", rr * s, 0.016, (dx * s, 0, rr * s * 0.5), M["nuvem"], 'Y', nu, 28)
        chave(nu, "location", q, cx, 0); seno(nu, "location", 0, 0.05, 150, rng.random() * 6)

    # terra da promissão ao fundo, à direita
    xs = [0.5 + 1.35 * i / 50 for i in range(51)]
    terra = recorte("terra", xs, lambda x: 0.16 + 0.62 * math.exp(-((x - 1.4) / 0.42) ** 2) + 0.2 * math.exp(-((x - 0.95) / 0.25) ** 2), [M["terra"]], pai=cena)
    terra.location = (0, 2.32, ZP)
    xs = [0.3 + 1.55 * i / 40 for i in range(41)]
    praia = recorte("praia", xs, lambda x: 0.12 + 0.2 * math.exp(-((x - 1.3) / 0.6) ** 2), [M["areia"]], pai=cena)
    praia.location = (0, 2.24, ZP)
    for o, at in ((terra, 12), (praia, 16)):
        chave(o, "location", q + at, ZP - 1.7, 2); chave(o, "location", q + at + 26, ZP, 2, 'CUBIC', 'EASE_OUT')
    for k, (px, pz, ph) in enumerate(((1.12, 0.28, 0.5), (1.6, 0.42, 0.62))):
        pal = vazio(f"palmeira{k}", (px, -0.04, pz), terra)
        tr = caixa(f"tronco{k}", (0.03, 0.012, ph), (0, 0, ph / 2), M["madeira"], pal); tr.rotation_euler = (0, math.radians(6 - 12 * k), 0)
        for a in (-70, -35, 0, 35, 70):
            fo = novo_obj(f"folha_p{k}{a}", malha_de("fp", [(0, 0, 0), (0.05, 0, 0.13), (0, 0, 0.3), (-0.05, 0, 0.13)], [(0, 1, 2, 3)]), [M["terra2"]], pal)
            fo.location = (0, -0.008, ph); fo.rotation_euler = (0, math.radians(a), 0)

    # fileiras de ondas: dobradas sobre a página, levantam uma a uma, do fundo para a frente
    fil = ((2.12, 0.56, "mar1", 0.62, 0.0), (1.86, 0.5, "mar2", 0.5, 1.1), (1.02, 0.58, "mar2", 0.56, 2.3),
           (0.72, 0.46, "mar3", 0.46, 0.6), (0.42, 0.32, "mar3", 0.5, 1.9))
    for k, (y, alt_o, mat, lam, fase) in enumerate(fil):
        xs = [-1.8 + 3.6 * i / 200 for i in range(201)]
        def topo(x, a=alt_o, l=lam, f=fase):
            borda = min(1.0, (1.8 - abs(x)) / 0.12)
            return (a * (0.6 + 0.4 * (1 - abs(math.sin(math.pi * x / l + f))) ** 1.25)) * max(borda, 0.0) ** 0.5 + 0.001
        o = recorte(f"onda{k}", xs, topo, [M[mat], M["espuma"]], cap=0.04, pai=cena)
        o.location = (0, y, ZP + 0.002)
        q0 = q + 6 + 5 * k
        chave(o, "location", q0, -alt_o - 0.02, 2); chave(o, "location", q0 + 22, ZP + 0.002, 2, 'CUBIC', 'EASE_OUT')
        chave(o, "location", q, 0.0, 0); seno(o, "location", 0, 0.07, 70 + 9 * k, fase * 2)

    # o navio sobe por entre as ondas e segue rumo à terra
    nav = criar_navio(M, cena)
    z = nav.location.z
    chave(nav, "location", q + 24, -1.6, 2); chave(nav, "location", q + 56, z, 2, 'BACK', 'EASE_OUT', volta=0.9)
    seno(nav, "location", 2, 0.028, 64, 0.5)
    chave(nav, "location", q + 24, -0.5, 0); chave(nav, "location", FIM + 40, 0.05, 0)
    for fc in fcurvas(nav):
        if fc.data_path == "location" and fc.array_index == 0:
            for kp in fc.keyframe_points: kp.interpolation = 'LINEAR'
    chave(nav, "rotation_euler", q, 0.0, 1); seno(nav, "rotation_euler", 1, math.radians(3.2), 64, 2.0)
    return cena

# ───────────────────────── poeira dourada
def criar_poeira(M):
    rng = random.Random(11)
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=1, radius=1.0)
    me = bpy.data.meshes.new("po"); bm.to_mesh(me); bm.free()
    me.materials.append(M["po"])
    for i in range(90):
        o = bpy.data.objects.new(f"po{i}", me); bpy.context.scene.collection.objects.link(o)
        q0 = rng.randint(ABRE0 + 22, FIM - 30); dur = rng.randint(55, 110)
        x, y = rng.uniform(-1.6, 1.6), rng.uniform(0.3, 2.5)
        if q0 < ABRE1: x = rng.uniform(-0.25, 0.5)
        dy = rng.uniform(-0.3, 0.3)
        if q0 + dur > SOBE + 20: y, dy = rng.uniform(2.2, 2.42), rng.uniform(-0.03, 0.03)   # atrás do navio, à frente do céu
        r = rng.uniform(0.008, 0.02)
        sub = rng.uniform(1.2, 2.8)
        chave(o, "location", q0, (x, y, ZP + 0.05)); chave(o, "location", q0 + dur, (x + rng.uniform(-0.4, 0.4), y + dy, ZP + sub))
        for fc in fcurvas(o):
            for kp in fc.keyframe_points: kp.interpolation = 'LINEAR'
        chave(o, "scale", q0, (0, 0, 0)); chave(o, "scale", q0 + dur * 0.3, (r, r, r)); chave(o, "scale", q0 + dur, (0, 0, 0))
        chave(o, "scale", 0, (0, 0, 0))

# ───────────────────────── mesa, luz, câmera
def criar_cenario(M):
    caixa("mesa", (60, 60, 0.2), (0, 6, -0.1), M["mesa"])
    mundo = bpy.data.worlds.new("mundo"); bpy.context.scene.world = mundo; mundo.use_nodes = True
    nt = mundo.node_tree; bg = nt.nodes["Background"]
    co = nt.nodes.new("ShaderNodeTexCoord"); sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    rampa = nt.nodes.new("ShaderNodeValToRGB")
    rampa.color_ramp.elements[0].position = 0.45; rampa.color_ramp.elements[0].color = (0.012, 0.01, 0.012, 1)
    rampa.color_ramp.elements[1].position = 1.0; rampa.color_ramp.elements[1].color = (0.5, 0.36, 0.22, 1)
    mr = nt.nodes.new("ShaderNodeMapRange"); mr.inputs["From Min"].default_value = -1; mr.inputs["From Max"].default_value = 1
    nt.links.new(co.outputs["Generated"], sep.inputs["Vector"]); nt.links.new(sep.outputs["Z"], mr.inputs["Value"])
    nt.links.new(mr.outputs["Result"], rampa.inputs["Fac"]); nt.links.new(rampa.outputs["Color"], bg.inputs["Color"])
    bg.inputs["Strength"].default_value = 0.6

    def luz(nome, tipo, pos, alvo, energia, cor, tam=1.0, cone=None):
        d = bpy.data.lights.new(nome, tipo); d.energy = energia; d.color = cor
        if tipo == 'AREA': d.size = tam
        else: d.shadow_soft_size = tam
        if cone: d.spot_size = math.radians(cone); d.spot_blend = 0.6
        if hasattr(d, "shadow_maximum_resolution"): d.shadow_maximum_resolution = ARGS["sombra"]
        o = bpy.data.objects.new(nome, d); bpy.context.scene.collection.objects.link(o); o.location = pos
        o.rotation_euler = (Vector(alvo) - Vector(pos)).to_track_quat('-Z', 'Y').to_euler()
        return o
    luz("chave", 'AREA', (-3.6, -3.2, 6.5), (0.3, 1.4, 0.4), 1500, (1.0, 0.9, 0.76), tam=3.5)
    luz("preench", 'AREA', (5.0, -4.0, 3.0), (0, 1.4, 0.8), 260, (0.62, 0.74, 1.0), tam=5.0)
    luz("contra", 'SPOT', (1.5, 7.5, 5.5), (0, 1.4, 0.8), 1800, (1.0, 0.78, 0.5), tam=0.6, cone=55)
    # brilho que sai de dentro do livro
    d = bpy.data.lights.new("brilho", 'POINT'); d.color = (1.0, 0.72, 0.3); d.shadow_soft_size = 0.5
    if hasattr(d, "shadow_maximum_resolution"): d.shadow_maximum_resolution = ARGS["sombra"]
    b = bpy.data.objects.new("brilho", d); bpy.context.scene.collection.objects.link(b); b.location = (0.0, 1.4, ZP + 0.9)
    for q, e in ((0, 0), (ABRE0 + 26, 0), (ABRE1 + 6, 110), (SOBE, 90), (SOBE + 34, 0), (FIM, 0)):
        chave(d, "energy", q, e)
    calor = luz("calor", 'AREA', (0.0, -2.2, 1.0), (0, 1.4, 1.1), 0, (1.0, 0.72, 0.36), tam=4.0)
    calor.data.use_shadow = False
    for q, e in ((0, 0), (SOBE, 0), (SOBE + 34, CALOR), (FIM, CALOR)):
        chave(calor.data, "energy", q, e)

def criar_camera():
    cd = bpy.data.cameras.new("camera"); cd.lens = 35; cd.clip_start = 0.1; cd.clip_end = 200
    cam = bpy.data.objects.new("camera", cd); bpy.context.scene.collection.objects.link(cam)
    alvo = vazio("alvo")
    c = cam.constraints.new('TRACK_TO'); c.target = alvo; c.track_axis = 'TRACK_NEGATIVE_Z'; c.up_axis = 'UP_Y'
    #        quadro   posição da câmera        para onde olha
    chaves = ((-40,   (3.1, -3.55, 6.6),       (1.0, 1.35, 0.3)),
              (0,     (2.55, -3.1, 5.7),       (1.0, 1.35, 0.3)),
              (ABRE0, (1.95, -2.6, 4.7),       (1.0, 1.35, 0.3)),
              (ABRE1 - 8, (0.15, -2.9, 6.5),   (0.0, 1.3, 0.2)),
              (SOBE + 4,  (0.0, -4.2, 5.6),    (0.0, 1.35, 0.5)),
              (SOBE + 50, (0.0, -6.0, 3.1),    (0.0, 1.5, 1.3)),
              (FIM,   (-0.75, -2.3, 1.68),     (0.0, 1.45, 1.18)),
              (FIM + 50, (-0.9, -1.6, 1.55),   (0.05, 1.45, 1.12)))
    for q, pos, olha in chaves:
        chave(cam, "location", q, pos); chave(alvo, "location", q, olha)
    cd.dof.use_dof = True; cd.dof.focus_object = alvo
    for q, f in ((0, 2.2), (ABRE1, 1.4), (SOBE + 50, 0.8), (FIM, 0.55)):
        chave(cd.dof, "aperture_fstop", q, f)
    bpy.context.scene.camera = cam
    return cam

# ───────────────────────── render
def configurar(cena):
    L = ARGS["largura"]
    r = cena.render
    r.resolution_x, r.resolution_y, r.resolution_percentage = L, (L * 9 // 16 if ARGS["deitado"] else L * 16 // 9), 100
    r.fps = FPS
    cena.frame_start, cena.frame_end = 0, FIM
    for motor in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE"):
        try:
            r.engine = motor; break
        except TypeError:
            pass
    ee = cena.eevee
    ee.taa_render_samples = ARGS["amostras"]
    for nome, val in (("use_raytracing", True), ("use_shadows", True), ("use_gtao", True)):
        if hasattr(ee, nome): setattr(ee, nome, val)
    if ARGS["borrao"]:
        r.use_motion_blur = True; r.motion_blur_shutter = 0.35
    cena.view_settings.view_transform = ARGS["vista"]
    try: cena.view_settings.look = 'AgX - Punchy' if ARGS["vista"] == 'AgX' else 'None'
    except TypeError: pass
    r.image_settings.file_format = 'PNG'; r.image_settings.color_mode = 'RGB'; r.image_settings.compression = 15

def main():
    limpar()
    cena = bpy.context.scene
    M = criar_materiais()
    criar_cenario(M)
    criar_livro(M)
    criar_historia_navio(M)
    criar_poeira(M)
    criar_camera()
    configurar(cena)
    saida = ARGS["saida"]; os.makedirs(saida, exist_ok=True)
    if ARGS["quadros"]:
        for q in [int(x) for x in ARGS["quadros"].split(",")]:
            cena.frame_set(q); cena.render.filepath = os.path.join(saida, f"q{q:04d}.png")
            bpy.ops.render.render(write_still=True)
    else:
        cena.frame_start, cena.frame_end, cena.frame_step = ARGS["ini"], ARGS["fim"], ARGS["passo"]
        cena.render.filepath = os.path.join(saida, "q")
        bpy.ops.render.render(animation=True)

main()
