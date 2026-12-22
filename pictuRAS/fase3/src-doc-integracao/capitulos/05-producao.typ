#import "../template.typ": *

= Preparação para produção

== Robustez

#tab([Tratamento de erros, limites e quotas],
  tabela(colunas: (4.6cm, 1fr), tamanho: 8.5pt,
    [Situação], [Comportamento],
    [Parâmetros inválidos], [400 com uma frase que explica o motivo, antes de qualquer processamento],
    [União acima do limite de duração], [403 com a duração e o limite; nenhuma operação é gasta],
    [Quota diária esgotada], [403, como na base. O corte conta uma operação qualquer que seja o número de trechos],
    [Um vídeo da união falha], [Sem resultado parcial; a mensagem diz «Video 2 of 3: …»; os ficheiros temporários são apagados],
    [Vídeo sem som], [O corte funciona sem pista de som; a união usa silêncio, ou nenhuma pista se nenhum vídeo tiver som],
    [Vídeo de telemóvel rodado], [Mantém a orientação. A base trocava largura e altura nestes vídeos; o erro foi corrigido],
    [Imagem corrompida ou mensagem ilegível], [Códigos 2800 a 2803 com mensagem para o utilizador; o _worker_ continua],
    [RabbitMQ em baixo], [O `blur_faces_tool` volta a ligar-se],
    [_Worker_ interrompido], [A mensagem não confirmada volta à fila],
    [Vídeo apagado do projeto], [Os seus cortes são removidos e ele sai da união],
  ),
)

== Configuração e _deployment_

#tab([Variáveis de ambiente novas (`docker-compose.yaml`)],
  tabela(colunas: (4.2cm, 1.6cm, 3.6cm, 1fr), tamanho: 8.5pt,
    [Variável], [Valor], [Serviços], [Efeito],
    [`VIDEO_JOIN_MAX_CLIPS`], [10], [`projects`, `video_tool`], [Número máximo de vídeos por união],
    [`FACE_SCORE_THRESHOLD`], [0.6], [`video_tool`, `blur_faces_tool`], [Confiança mínima para tapar um rosto],
    [`FACE_DETECT_MAX_SIDE`], [960], [`video_tool`, `blur_faces_tool`], [Tamanho da imagem usada na deteção, em píxeis],
    [`FACE_HOLD_SECONDS`], [0.4], [`video_tool`], [Tempo em que um rosto perdido continua tapado],
  ),
)

O serviço novo segue os da base: imagem `python:3.11-slim`, reinício automático e arranque só depois de o RabbitMQ estar saudável. O modelo vem no repositório, sem _download_. Não foram acrescentados segredos. Quem atualizar uma instalação existente tem de reconstruir também o `rabbitmq`, que recebeu uma fila.

== Registo e documentação

Cada trabalho regista a mensagem, as ferramentas, o número de vídeos ou de rostos, o tempo e o erro, se houver. O `README.md` descreve as ferramentas, os atalhos e as limitações para quem usa; o `AGENTS.md` descreve os contratos e as regras para quem mantém.

== O que faltaria numa instalação real

- *Réplicas do `video_tool`.* A desfocagem de rostos é o efeito mais pesado e há um único _worker_ de vídeo. A solução da Fase 2 (réplicas automáticas) resolveria isto, mas não faz parte desta base.
- *Limites de CPU e memória* e _health checks_ dos _workers_, que a base também não define.
- *Devolver as operações de vídeo* quando um trabalho falha ou é cancelado. A base só devolve as avançadas.
- *Segredos fora do repositório* e certificados internos válidos, problemas já assinalados no `AGENTS.md`.
