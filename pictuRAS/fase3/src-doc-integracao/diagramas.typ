// Diagramas desenhados em Typst, sem pacotes externos.
#let novo = rgb("#CDE8D0")
#let alterado = rgb("#FBE3C2")
#let igual = rgb("#EEEEEE")

#let caixa(x, y, w, h, cor, corpo) = place(dx: x * 1cm, dy: y * 1cm, box(width: w * 1cm, height: h * 1cm,
  fill: cor, stroke: 0.6pt + gray.darken(30%), radius: 3pt, inset: 3pt, align(center + horizon, { set par(justify: false); text(size: 7.5pt, corpo) })))
#let etiqueta(x, y, w, corpo) = place(dx: x * 1cm, dy: y * 1cm, box(width: w * 1cm, align(center, text(size: 7pt, corpo))))
#let seta(x1, y1, x2, y2, tracejada: false, dupla: false) = {
  let dx = x2 - x1
  let dy = y2 - y1
  let n = calc.sqrt(dx * dx + dy * dy)
  let (ux, uy) = (dx / n, dy / n)
  let t = if tracejada { (paint: gray.darken(40%), thickness: 0.7pt, dash: "dashed") } else { 0.7pt + gray.darken(40%) }
  place(line(start: (x1 * 1cm, y1 * 1cm), end: (x2 * 1cm, y2 * 1cm), stroke: t))
  let ponta(px, py, ux, uy) = place(polygon(fill: gray.darken(40%), (px * 1cm, py * 1cm),
    ((px - 0.2 * ux - 0.08 * uy) * 1cm, (py - 0.2 * uy + 0.08 * ux) * 1cm),
    ((px - 0.2 * ux + 0.08 * uy) * 1cm, (py - 0.2 * uy - 0.08 * ux) * 1cm)))
  ponta(x2, y2, ux, uy)
  if dupla { ponta(x1, y1, -ux, -uy) }
}

#let componentes = block(width: 16cm, height: 11.6cm, {
  caixa(5, 0, 6, 1.5, alterado, [*frontend* (Next.js)\ editor de cortes, diálogo de união, opções de rostos, avisos])
  caixa(5.7, 2.3, 4.6, 0.8, igual, [*nginx*])
  caixa(1.2, 3.9, 3.4, 0.9, igual, [*apiGateway*])
  caixa(11.4, 3.9, 3.4, 0.9, alterado, [*wsGateway*\ evento `process-notice`])
  caixa(0, 5.7, 5.8, 1.7, alterado, [*projects*\ `pipelineRules.js`, `mediaJobs.js` (novos)\ rotas de _pipeline_, _preview_ e _process_])
  caixa(8.1, 5.9, 4.0, 1.3, alterado, [*RabbitMQ*\ nova `blur_faces_queue`])
  caixa(0, 8.3, 2.7, 0.9, igual, [*users*\ perfis e quotas])
  caixa(3.1, 8.3, 2.7, 0.9, igual, [*img_storage*\ SeaweedFS])
  caixa(5.9, 9.0, 4.7, 2.2, alterado, [*video_tool*\ `timeline.py`, `join.py` (novos)\ `video_processor.py`, `effects.py`])
  caixa(10.9, 9.0, 2.5, 2.2, novo, [*blur_faces_tool*\ rostos em imagens])
  caixa(13.7, 9.0, 2.3, 2.2, igual, [outras ferramentas de imagem])
  caixa(12.7, 5.7, 3.3, 1.7, novo, [`Tools/utils/faces.py`\ modelo YuNet; usado pelo `video_tool` e pelo `blur_faces_tool`])
  seta(8, 1.5, 8, 2.3)
  seta(6.5, 3.1, 3.2, 3.9)
  seta(9.5, 3.1, 13, 3.9, dupla: true)
  seta(2.9, 4.8, 2.9, 5.7)
  seta(5.8, 6.55, 8.1, 6.55, dupla: true)
  seta(11.5, 5.9, 12.6, 4.8)
  seta(1.4, 7.4, 1.4, 8.3)
  seta(4.4, 7.4, 4.4, 8.3)
  seta(9, 7.2, 8.4, 9.0, dupla: true)
  seta(10.6, 7.2, 11.6, 9.0, dupla: true)
  seta(11.8, 7.2, 14.4, 9.0, dupla: true)
  place(dx: 0cm, dy: 9.9cm, stack(spacing: 4pt, ..((novo, [novo]), (alterado, [alterado]), (igual, [sem alterações])).map(((c, t)) =>
    stack(dir: ltr, spacing: 4pt, box(width: 0.4cm, height: 0.28cm, fill: c, stroke: 0.4pt + gray), text(size: 7.5pt, t)))))
})

#let sequencia(participantes, passos, largura: 16) = {
  let n = participantes.len()
  let col = largura / n
  let cx(i) = col * (i + 0.5)
  let dy = 0.74
  let alt = 1.1 + dy * passos.len() + 0.3
  block(width: largura * 1cm, height: alt * 1cm, {
    for (i, p) in participantes.enumerate() {
      caixa(cx(i) - col * 0.45, 0, col * 0.9, 0.65, rgb("#F3E3D3"), strong(p))
      place(line(start: (cx(i) * 1cm, 0.65cm), end: (cx(i) * 1cm, alt * 1cm), stroke: (paint: gray, thickness: 0.5pt, dash: "dashed")))
    }
    for (k, (a, b, t)) in passos.enumerate() {
      let y = 1.4 + dy * k
      if a == b {
        place(dx: (cx(a) - col * 0.47) * 1cm, dy: (y - 0.36) * 1cm, box(width: col * 0.94cm, fill: rgb("#FFF9F0"), stroke: 0.4pt + gray, inset: 2.5pt, align(center, { set par(justify: false); text(size: 6.5pt, t) })))
      } else {
        seta(cx(a), y, cx(b), y)
        let e = calc.min(cx(a), cx(b))
        let w = calc.abs(cx(a) - cx(b))
        place(dx: e * 1cm, dy: (y - 0.35) * 1cm, box(width: w * 1cm, align(center, box(fill: white, inset: (x: 2pt), text(size: 6.8pt, t)))))
      }
    }
  })
}

#let sequencia-uniao = sequencia(
  ([Browser], [projects], [users], [RabbitMQ], [video_tool], [wsGateway]),
  (
    (0, 1, [`POST /process`]),
    (1, 1, [validação (400)]),
    (1, 2, [perfil do utilizador]),
    (1, 1, [duração (403)]),
    (1, 2, [reserva operações (403)]),
    (1, 3, [1 mensagem: `join: [...]`]),
    (3, 4, [`video_queue`]),
    (4, 4, [_pipeline_ de cada vídeo]),
    (4, 5, [`video-progress` (0–70 %)]),
    (4, 4, [junta (70–100 %)]),
    (4, 3, [sucesso e _ack_ no fim]),
    (3, 1, [`project_queue`]),
    (1, 1, [guarda um só resultado]),
    (1, 5, [conclusão, via `ws_queue`]),
    (5, 0, [atualiza os resultados]),
  ),
)

#let ordem = block(width: 16cm, height: 1.9cm, {
  caixa(0, 0.2, 3.2, 1.3, novo, [*1.* `remove_segments`\ tempos do original])
  caixa(3.9, 0.2, 3.2, 1.3, novo, [*2.* `blur_faces`\ imagem original])
  caixa(7.8, 0.2, 4.1, 1.3, igual, [*3.* restantes efeitos\ ordem do utilizador])
  caixa(12.6, 0.2, 3.4, 1.3, alterado, [*4.* `join_videos` *ou* `extract_frames`])
  seta(3.2, 0.85, 3.9, 0.85)
  seta(7.1, 0.85, 7.8, 0.85)
  seta(11.9, 0.85, 12.6, 0.85)
})
