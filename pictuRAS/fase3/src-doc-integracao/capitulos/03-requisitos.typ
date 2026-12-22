#import "../template.typ": *

= Requisitos

#let tab-inteira(legenda, corpo) = { show figure: set block(breakable: false); tab(legenda, corpo) }

Os casos de uso abaixo indicam só o que muda face à origem. Fluxos comuns da base (processar, acompanhar o progresso, cancelar, descarregar) mantêm-se.

== UC-F3-01 — Cortar trechos de um vídeo

*Fluxo principal.* O utilizador seleciona um vídeo e abre _Cut parts_. Põe o cursor no início do trecho e divide (tecla S), põe-no no fim e divide outra vez, e apaga a parte selecionada (Delete). A reprodução salta logo a parte apagada. Ao gravar, o corte fica no _pipeline_, o vídeo só é gerado no _Apply_.

#tab-inteira([UC-F3-01: diferenças face à origem],
  tabela(colunas: (4.2cm, 1fr, 1fr), tamanho: 8.5pt,
    [Origem], [Nesta versão], [Motivo],
    [G1: faixas de vídeo e áudio com vários clips], [Uma linha temporal por vídeo; juntar é outra ferramenta], [Cada ferramenta da base é um passo com parâmetros próprios],
    [G1: resultado final ≥ 5 s], [Têm de restar pelo menos 0,5 s], [Coerência com o `trim`, que aceita resultados curtos],
    [G2: um intervalo por operação], [Até 50 trechos numa só operação], [Evita recodificar e gastar uma operação por corte],
    [G1: só o dono edita], [Dono ou convidado com permissão de edição], [Regra de partilha da base, como no G2],
    [G1: campo `hh:mm:ss.mmm`], [Setas: um fotograma; com Shift: um segundo], [Dá a precisão necessária com menos interface],
  ),
)

== UC-F3-02 — Juntar vídeos

*Fluxo principal.* O utilizador abre _Join videos_, escolhe os vídeos e a ordem e grava. No _Apply_, cada vídeo passa pelos seus cortes e efeitos e só depois são juntos num ficheiro `joined-<primeiro>.mp4`. *Alternativo:* os vídeos que ficarem de fora são processados separadamente. *Exceção:* se um vídeo falhar, não há resultado parcial e a mensagem indica qual falhou.

#tab-inteira([UC-F3-02: diferenças face à origem],
  tabela(colunas: (4.2cm, 1fr, 1fr), tamanho: 8.5pt,
    [Origem], [Nesta versão], [Motivo],
    [G1: 5 vídeos (registado) e 20 (_premium_)], [2 a 10 para todos, configurável], [O limite que protege o sistema é a duração final],
    [G1: até 10 min (registado), sem limite (_premium_)], [60 s (registado) e 600 s (_premium_), após cortes e velocidade], [São os limites de duração dos perfis da base],
    [G2: 30 fps fixos], [Taxa do primeiro vídeo, no máximo 60 fps], [Não degrada vídeos a 50 ou 60 fps],
    [G2: nome do resultado escolhido], [Nome gerado, sem colidir com outros], [A base não tem nomes escolhidos para resultados],
  ),
)

== UC-F3-03 — Desfocar rostos em imagens e vídeos

*Fluxo principal.* O utilizador abre _Blur faces_, escolhe o estilo (desfocar ou píxeis) e a intensidade e grava. No _Apply_, o sistema procura rostos em cada imagem e em cada fotograma e tapa-os. *Alternativo:* se não encontrar rostos num ficheiro, entrega o resultado e avisa para o verificar.

#tab-inteira([UC-F3-03: diferenças face à origem],
  tabela(colunas: (4.2cm, 1fr, 1fr), tamanho: 8.5pt,
    [Origem], [Nesta versão], [Motivo],
    [Só vídeos], [Imagens e vídeos, com o mesmo código], [Ferramentas polimórficas da base],
    [G5: deteção a cada 3 fotogramas], [Todos os fotogramas, e o rosto continua tapado 0,4 s depois de se perder], [Um fotograma por tapar chega para identificar a pessoa],
    [G6: rostos e matrículas], [Só rostos], [Exigiria outro modelo; fica como trabalho futuro],
    [G6: confiança ≥ 0,65], [≥ 0,60, configurável], [É pior falhar um rosto do que tapar a mais],
    [G6: sem rostos, devolve a operação], [Avisa, mas não devolve], [A análise foi feita; a base também não devolve legendas sem fala],
  ),
)

== Requisitos funcionais

#tab([Requisitos funcionais e critérios de aceitação],
  tabela(colunas: (3.1cm, 1fr, 1fr, 1.9cm), tamanho: 8.5pt,
    [ID], [Requisito], [Critério de aceitação], [Prioridade],
    [REQ-F3-CUT-001], [Dividir o vídeo no cursor e apagar ou repor a parte selecionada], [Dividir aos 3 s e aos 6 s e apagar o meio deixa 7 s de um vídeo de 10 s], [#must],
    [REQ-F3-CUT-002], [Reproduzir a edição sem processamento no servidor], [A reprodução passa da última imagem antes do corte para a primeira depois], [#must],
    [REQ-F3-CUT-003], [Desfazer e refazer], [Ctrl+Z e Ctrl+Shift+Z repõem cada estado], [#should],
    [REQ-F3-CUT-004], [Gerar o vídeo sem os trechos, em imagem e som], [Imagem e som dos trechos não aparecem no resultado], [#must],
    [REQ-F3-CUT-005], [Recusar cortes inválidos], [Fim antes do início, sobreposição, mais de 50 ou menos de 0,5 s restantes: 400 com o motivo], [#must],
    [REQ-F3-JOIN-001], [Juntar 2 a 10 vídeos pela ordem escolhida], [O resultado mostra os vídeos por essa ordem], [#must],
    [REQ-F3-JOIN-002], [Aplicar primeiro o _pipeline_ de cada vídeo], [Um vídeo cortado entra já cortado; os outros não mudam], [#must],
    [REQ-F3-JOIN-003], [Aceitar vídeos com tamanho, taxa e som diferentes], [Tamanho do primeiro, sem deformar; silêncio onde não há som], [#must],
    [REQ-F3-JOIN-004], [Respeitar o limite de duração do perfil], [70 s num perfil de 60 s: 403, sem gastar operações], [#must],
    [REQ-F3-JOIN-005], [Não deixar resultados parciais], [Com um vídeo inválido, falha tudo e não fica nenhum ficheiro], [#must],
    [REQ-F3-FACE-001], [Tapar todos os rostos detetados, em imagens e vídeos], [O mesmo detetor não encontra nenhum rosto no resultado], [#must],
    [REQ-F3-FACE-002], [Escolher estilo e intensidade], [2 estilos e 3 intensidades; outros valores: 400], [#must],
    [REQ-F3-FACE-003], [Avisar quando não há rostos], [Aparece um aviso com o nome do ficheiro], [#must],
    [REQ-F3-FACE-004], [Exigir conta], [Utilizador anónimo: 403], [#must],
    [REQ-F3-PIPE-001], [Manter a ordem fixa das ferramentas com lugar próprio], [Adicionar por qualquer ordem resulta na mesma sequência; reordenar contra ela: 400], [#must],
    [REQ-F3-PIPE-002], [Recusar juntar e extrair fotogramas no mesmo _pipeline_], [400 com o motivo], [#must],
    [REQ-F3-PIPE-003], [Atualizar o _pipeline_ quando um vídeo é apagado], [Os cortes desse vídeo desaparecem e ele sai da união], [#must],
  ),
) <tab-rf>

== Requisitos não funcionais

#tab-inteira([Requisitos não funcionais],
  tabela(colunas: (3.1cm, 2.3cm, 1fr, 1fr), tamanho: 8.5pt,
    [ID], [Atributo], [Requisito], [Critério de aceitação],
    [REQ-F3-CUT-006], [Exatidão], [Som e imagem sincronizados com qualquer número de cortes], [Diferença entre pistas < 50 ms],
    [REQ-F3-CUT-007], [Desempenho], [Cortar não é mais lento do que aplicar um efeito da base], [Tempo ≤ ao do brilho no mesmo vídeo],
    [REQ-F3-FACE-005], [Privacidade], [As imagens não saem do servidor e a ocultação não é reversível], [Modelo local; o rosto é reduzido a 3–7 blocos antes de ser suavizado],
    [REQ-F3-FACE-006], [Desempenho], [Tempo de deteção em vídeo aceitável em CPU], [≤ 3 × a duração, a 720p e 30 fps, em 4 CPU],
    [REQ-F3-PIPE-004], [Fiabilidade], [Uma falha do _worker_ não perde o trabalho], [_Ack_ só depois da resposta; mensagens inválidas não o param],
    [REQ-F3-PIPE-005], [Compatibilidade], [As funcionalidades da base não regridem], [Todos os testes da base passam sem alterações],
  ),
) <tab-rnf>

== Impacto nos modelos existentes

- *Casos de uso:* três novos, associados ao Utilizador Registado e ao _Premium_. O utilizador anónimo não os usa: não pode carregar vídeos nem usar ferramentas avançadas.
- *Modelo de domínio:* sem entidades novas. Uma `Tool` pode agora referir uma lista de vídeos (união) ou de intervalos (corte), e um `Result` pode ter origem em vários vídeos; fica associado ao primeiro.
- *Requisitos da base:* a duração máxima por perfil passa a aplicar-se também ao vídeo junto. As operações contam-se como antes, uma por efeito e por vídeo; a união soma uma.
