CRIARPOL - Criação Automática de Polilinhas Fechadas
@CarolinaReaper0
_________________________________________________________________________________________

*Descrição*
	
A rotina CRIARPOL foi desenvolvida para automatizar a identificação de áreas fechadas em desenhos CAD e converter seus contornos em polilinhas fechadas.
A ferramenta é especialmente útil para desenhos importados, arquivos provenientes de terceiros ou geometrias compostas por linhas, arcos e outros elementos fragmentados 
que precisam ser transformados em limites contínuos para cálculos de área, parcelamentos, superficies, lotes ou outras aplicações do AutoCAD e Civil 3D.

_________________________________________________________________________________________

*Principais Funcionalidades*

- Detecta automaticamente regiões completamente fechadas.
- Aceita geometrias compostas por:
	+ LINE
	+ ARC
	+ CIRCLE
	+ ELLIPSE
	+ LWPOLYLINE
	+ POLYLINE
	+ SPLINE
- Cria polilinhas de contorno para cada área identificada.
- Remove hatches temporários utilizados durante o processamento.
- Remove a geometria original fragmentada após a criação das polilinhas.
- Agrupa toda a operação em um único comando Undo.

_________________________________________________________________________________________

*Comando*

	CRIARPOL

_________________________________________________________________________________________

*Fluxo de Funcionamento*


1. Seleção das Geometrias

Ao executar o comando, a rotina solicita a seleção de todos os elementos que delimitam as áreas:

	Select all fragmented geometry surrounding the areas:


2. Identificação das Áreas

A rotina calcula a área total ocupada pelos objetos selecionados e realiza uma série de testes internos utilizando hatches temporários para localizar regiões fechadas.


3. Geração das Polilinhas

Para cada área encontrada:
- É criado um hatch temporário.
- O hatch é convertido em uma Boundary.
- A Boundary é convertida em uma Polyline fechada.


4. Limpeza do Desenho

Após a criação dos contornos:
- Os hatches temporários são apagados.
- As entidades utilizadas como base são removidas.
- Permanecem apenas as polilinhas resultantes.

_________________________________________________________________________________________

*Exemplo de Aplicação*

Antes

- Linhas independentes
- Arcos desconectados
- Contornos importados
- Desenhos explodidos

Depois

- Polilinhas fechadas
- Prontas para cálculo de área
- Prontas para lotes
- Prontas para superfícies
- Prontas para parcelamentos

_________________________________________________________________________________________

*Casos de Uso*

- Delimitação de lotes.
- Conversão de levantamentos importados.
- Criação de áreas para parcelamentos.
- Preparação de geometrias para superfícies e bacias.

_________________________________________________________________________________________

*Limitações*

Áreas devem estar fechadas
- A rotina somente identifica regiões totalmente fechadas.
- Pequenas aberturas no contorno impedirão a criação da polilinha.

Desempenho
- Em desenhos muito extensos ou contendo milhares de entidades, o tempo de processamento pode aumentar devido à análise das áreas internas.

_________________________________________________________________________________________

*Resultado Esperado*

Ao final da execução, a rotina retorna uma mensagem semelhante a:
	
	Successfully created X boundary polylines and deleted original fragmented lines.

_________________________________________________________________________________________

*Licença*

MIT License

