#!/usr/bin/env python3
"""Demo da defesa da Fase 2 (RNF-02): prepara projetos de vídeo e dispara-os de uma vez.

Antes da defesa (com a stack a correr e `medir.py videos` já feito):
    python3 ../medicoes/demo.py preparar --n 6
Durante a demo:
    python3 ../medicoes/demo.py disparar

Usa as funções de medir.py (mesmo utilizador premium, mesmo vídeo de 60 s,
mesma ferramenta de brilho). Guarda o estado em medicoes/demo_estado.json.
Written with AI assistance (Claude) and reviewed by the group (PL3-G7).
"""
import argparse
import json
import sys
import uuid
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import medir as m  # noqa: E402

ESTADO = m.AQUI / "demo_estado.json"


def preparar(a):
    video = m.VIDEOS / "v60s.mp4"
    if not video.exists():
        sys.exit("Falta v60s.mp4: corra primeiro `python3 ../medicoes/medir.py videos`.")
    email = f"demo-{uuid.uuid4().hex[:6]}@picturas.test"
    st, r, _ = m.api("POST", "/users", {"name": "Demo PL3-G7", "email": email,
                                         "password": "demo12345", "type": "premium"})
    if st != 201:
        sys.exit(f"Falha a registar utilizador ({st}): {r}")
    uid, token = r["user"]["_id"], r["jwt"]
    pids = []
    for i in range(a.n):
        pid, _ = m.preparar_projeto_video(uid, token, video, round(1.2 + 0.01 * i, 2))
        pids.append(pid)
        m.log(f"projeto {i + 1}/{a.n} pronto")
    ESTADO.write_text(json.dumps({"uid": uid, "token": token, "pids": pids}, indent=2))
    m.log(f"Pronto. Login no browser: {email} / demo12345")


def disparar(_):
    e = json.loads(ESTADO.read_text())
    for pid in e["pids"]:
        ver = str(m.versao(e["uid"], pid, e["token"]))
        st = m.api("POST", f"/projects/{e['uid']}/{pid}/process", {}, e["token"],
                   {"X-Project-Version": ver})[0]
        m.log(f"process {pid}: {st}")
    m.log("Trabalhos na video_queue. Ver: docker compose ps video_tool")


def main():
    p = argparse.ArgumentParser()
    sp = p.add_subparsers(dest="cmd", required=True)
    pr = sp.add_parser("preparar")
    pr.add_argument("--n", type=int, default=6)
    pr.set_defaults(f=preparar)
    sp.add_parser("disparar").set_defaults(f=disparar)
    a = p.parse_args()
    a.f(a)


if __name__ == "__main__":
    main()
