#import "../template.typ": *

#counter(heading).update(0)
#set heading(numbering: "A.1")

= Instruções de execução

*Pré-requisitos:* Docker com Compose, 8 GB de RAM e cerca de 15 GB de disco. Se já existir uma instalação do PictuRAS da Fase 1, correr antes `docker compose down -v --remove-orphans`, que *apaga os dados* dessa instalação.

*Lançar a solução* (na pasta do repositório, ramo `fase3`):

```sh
docker compose up -d --build     # a primeira vez demora 15 a 30 minutos
```

Abrir `https://localhost:8080`, aceitar o certificado e criar uma conta. Em `samples/video/` há vídeos para experimentar.

*Experimentar as funcionalidades:*

+ Criar um projeto com dois vídeos e uma imagem com um rosto.
+ Com um vídeo selecionado, abrir _Cut parts_: S no início do trecho, S no fim, Delete, _Save_.
+ Abrir _Blur faces_, escolher o estilo e gravar.
+ Abrir _Join videos_, ordenar e gravar.
+ Carregar em _Apply_ e descarregar os resultados.

*Correr os testes.* O _worker_ de vídeo precisa de Python 3.11 e de `ffmpeg`; o frontend precisa de Node 22.6 ou superior.

```sh
# Worker de vídeo (127) - a partir da raiz do repositório
cd Tools/video && python3 -m venv .venv && .venv/bin/pip install -r requirements-dev.txt
.venv/bin/python -m pytest -q tests

# Rostos em imagens (11)
cd ../blur_faces && python3 -m venv .venv && .venv/bin/pip install -r requirements-dev.txt
.venv/bin/python -m pytest -q tests

# Regras do pipeline (22) e editor de cortes (8)
cd ../.. && docker compose run --rm --no-deps projects sh -c "node --test tests/*.test.js"
cd frontend && node --experimental-strip-types --test tests/*.test.mjs
```
