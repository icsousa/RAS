// =============================================================================
//  PictuRAS · RAS 2026/2027 · Relatório da Fase 3 - Integração de Funcionalidades
//  Compilar:  typst compile --font-path fonts main.typ doc-integracao.pdf
// =============================================================================
#import "cover.typ": cover
#import "template.typ": *

#show: project
#set text(hyphenate: false)

#cover(
  title: "Fase 3 - Integração de Novas Funcionalidades",
  subtitle: "Cortar trechos, juntar vídeos e desfocar rostos",
  group: [Trabalho individual\
    #text(size: 9pt)[Commit de partida: `052310226c51fa57a17101c7bd1ad795674aac95`\
    Versão entregue: `635c86d` (ramo `fase3`)]],
  authors: ((name: "Ivo Costa Sousa", number: "pg63976"),),
  "Janeiro, 2027",
)

#set page(numbering: "i", number-align: center)
#counter(page).update(1)
#outline(title: [Índice], indent: auto, depth: 2)
#pagebreak(weak: true)
#outline(title: [Lista de Figuras], target: figure.where(kind: image))
#outline(title: [Lista de Tabelas], target: figure.where(kind: table))

#set page(numbering: "1", number-align: center)
#counter(page).update(1)

#include "capitulos/01-introducao.typ"
#include "capitulos/02-funcionalidades.typ"
#include "capitulos/03-requisitos.typ"
#include "capitulos/04-arquitetura.typ"
#include "capitulos/05-producao.typ"
#include "capitulos/06-ia.typ"
#include "capitulos/07-testes.typ"
#include "capitulos/08-conclusao.typ"
#include "capitulos/99-anexos.typ"
