#import "../template.typ": *

= Funcionalidades escolhidas

#tab([Funcionalidades integradas, origem e estado],
  tabela(
    colunas: (2.3cm, 3cm, 1fr, 1fr, 1.9cm),
    tamanho: 8.5pt,
    [Funcionalidade], [Origem], [Aproveitado da especificação], [Alterado ou reescrito], [Estado],
    [Cortar trechos], [PL3-G1/UC-VID-001\ PL3-G2/UC-VID-003], [G1: dividir e apagar na linha temporal, desfazer e refazer, parte mínima de 0,05 s, som sincronizado. G2: marcar sem processar e só executar no _Apply_, original preservado], [Editor por vídeo em vez de uma linha temporal com várias faixas; até 50 cortes de uma vez; código novo], [Concluído],
    [Juntar vídeos], [PL3-G1/UC-VID-004\ PL3-G2/UC-VID-004], [G1: uma só operação qualquer que seja o número de vídeos, silêncio nos vídeos sem som. G2: lista com ordem, máximo de 10, tamanho do primeiro vídeo com barras], [Último passo do _pipeline_: cada vídeo leva primeiro os seus cortes e efeitos; código novo], [Concluído],
    [Desfocar rostos], [PL2-G5/UC-VID-004\ PL2-G6/UC-VID-003], [G5: modelo YuNet local, desfocagem ou píxeis. G6: três intensidades, deteção em todos os fotogramas, aviso quando não há rostos], [Também para imagens; em vídeo corre no `video_tool` e não num serviço à parte; sem matrículas; código novo], [Concluído],
  ),
) <tab-func>

Foram aproveitadas as especificações, não o código. As soluções da Fase 1 partiram da base do ano anterior, em que cada operação de vídeo era um trabalho separado. No repositório atual, um vídeo recebe o _pipeline_ inteiro numa só mensagem. As equipas de origem estão creditadas em `AUTHORS.md`.

== Justificação da escolha

*Interesse para os _stakeholders_*: Cortar e juntar são as operações de montagem mais comuns e faltavam: o `trim` da base só apara o início e o fim, e nenhum caso de uso permitia obter um vídeo a partir de vários. Desfocar rostos permite partilhar imagens e vídeos sem expor terceiros, com processamento local, o que também interessa ao administrador do sistema.

*Articulação entre si e com a base*: As três formam um percurso: tirar o que não interessa, tapar quem não deve aparecer e juntar o resultado. Todas combinam com os efeitos existentes (brilho, velocidade, legendas, entre outros).

*Escolha das equipas de origem*: No corte, só PL3-G1 e PL3-G2 especificaram a funcionalidade, a interação é a do PL3-G1 e o momento do processamento é o do PL3-G2, igual ao da base. Na união, seis equipas especificaram-na, estas duas foram escolhidas por definirem melhor os casos de vídeos diferentes entre si. Nos rostos, o PL2-G5 define o modelo e o PL2-G6 as intensidades e a análise fotograma a fotograma, sem esquecer que na apresentação da Fase 1 do meu grupo, PL3-G7, falamos da possibilidade desta funcionalidade.

*Tipo de media*: Desfocar rostos aplica-se a imagens e vídeos, porque o problema de privacidade é o mesmo. Cortar e juntar dependem do tempo e só se aplicam a vídeos. As imagens do mesmo projeto ignoram-nas e seguem com os outros efeitos.
