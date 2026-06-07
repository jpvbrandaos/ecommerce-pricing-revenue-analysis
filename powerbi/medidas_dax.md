# Medidas DAX: E-commerce Pricing & Revenue Analysis

Documentação das medidas do modelo do dashboard (`ecommerce.pbix`), exportadas direto do modelo com o DAX Studio. O modelo segue um esquema estrela: a tabela de fatos `orders`, a dimensão de calendário `Calendario`, a dimensão `DimDiscountTier` e a tabela do parâmetro What-If de simulação de desconto. As medidas ficam na tabela `Medidas` e estão organizadas nas pastas de exibição abaixo.

Total de medidas no modelo: **69**.

> Observação: duas medidas produzem texto com traço longo no painel. Para manter o padrão sem traços, recomendo ajustar no Power BI. Na medida `Texto Melhor Faixa Desconto`, troque os traços longos das faixas (de 0 a 20%, de 20 a 35% e assim por diante) por hífen simples. Na medida `Veredito Desconto`, troque o separador de traço por barra vertical. O código abaixo está fiel ao modelo atual.

---

## Receita

### Receita Total
```DAX
sum(orders[revenue])
```

### Ticket Médio
```DAX
[Receita Total] / [Total de Pedidos]
```

### Receita por Unidade
```DAX
DIVIDE(
    [Receita Total],
    [Unidades Vendidas]
)
```

### Receita Ano Anterior
```DAX
CALCULATE(
    [Receita Total],
    SAMEPERIODLASTYEAR(Calendario[Date])
)
```

### Receita YTD
```DAX
TOTALYTD(
    [Receita Total],
    Calendario[Date]
)
```

### Receita Mês Anterior
```DAX
CALCULATE(
    [Receita Total],
    DATEADD(Calendario[Date], -1, MONTH)
)
```

### Crescimento MoM %
```DAX
DIVIDE (
    [Receita Total] - [Receita Mês Anterior],
    [Receita Mês Anterior]
)
```

### % da Receita Total
```DAX
DIVIDE(
    [Receita Total],
    CALCULATE(
        [Receita Total],
        ALL()
    )
)
```

### Ranking Estado | Receita
*Formato:* `0`

```DAX
RANKX(
    ALLSELECTED(orders[state]),
    [Receita Total],
    ,
    DESC,
    Dense
)
```

### % Receita Acumulada (Pareto)
```DAX
VAR EstadoAtual = [Receita Total]
VAR Tabela =
    ADDCOLUMNS (ALLSELECTED(orders[state]), "@rev", [Receita Total])
VAR Acumulado =
    SUMX(FILTER(Tabela, [@rev] >= EstadoAtual), [@rev])
RETURN
    DIVIDE (Acumulado, CALCULATE([Receita Total], ALLSELECTED(orders[state])))
```

### Titulo Receita
```DAX
VAR YoY = [Crescimento YoY % Cartao]
RETURN
    "Evolução Mensal da Receita"
    & "  |  YoY "
    & FORMAT(YoY, "+0.00%;-0.00%;0.00%")
```

### Crescimento YoY % Cartao
*Formato:* `0.00%;-0.00%;0.00%`

```DAX
VAR AnoAtual =
    MAX(Calendario[Ano])

VAR ReceitaAnoAtual =
    CALCULATE(
        [Receita Total],
        Calendario[Ano] = AnoAtual
    )

VAR ReceitaAnoAnterior =
    CALCULATE(
        [Receita Total],
        Calendario[Ano] = AnoAtual - 1
    )

RETURN
    DIVIDE(
        ReceitaAnoAtual - ReceitaAnoAnterior,
        ReceitaAnoAnterior
    )
```

### Cor YoY
```DAX
SWITCH ( TRUE (),
    [Crescimento YoY % Cartao] >= 0.02, "#2E8B57",   -- verde: crescimento saudável
    [Crescimento YoY % Cartao] >= 0,    "#E8A33D",   -- âmbar: crescimento fraco
    "#C8553D"                                  -- vermelho: queda
)
```

### Receita Simulada
```DAX
VAR DescAtual = [Desconto Médio]
VAR DescNovo  = 'Par_Numérico | Simulação Desc'[Desconto Simulado Valor]
RETURN
    [Receita Total] * DIVIDE ( ( 100 - DescNovo ), ( 100 - DescAtual ) )
```

### Delta YoY R$
```DAX
[Receita Total] -[Receita Ano Anterior]
```

### Média Móvel (MMA5)
```DAX
VAR Periodo5M =
    DATESINPERIOD(
        Calendario[Date],
        MAX(Calendario[Date]),
        -5,
        MONTH
    )

VAR QtdMesesNoPeriodo =
    CALCULATE(
        DISTINCTCOUNT(Calendario[AnoMes]),
        Periodo5M
    )

VAR MediaMovel =
    AVERAGEX(
        Periodo5M,
        [Receita Total]
    )

RETURN
    IF(
        QtdMesesNoPeriodo = 5,
        MediaMovel,
        BLANK()
    )
```

### Meta YoY
*Formato:* `0`

```DAX
0
```

### Receita Ano Atual
```DAX
[Receita YTD]
```

### Titulo Visao Executiva
```DAX
VAR ReceitaBi =
    FORMAT(
        DIVIDE([Receita Total], 1000000000),
        "0.00"
    )

VAR ReceitaTexto =
    SUBSTITUTE(ReceitaBi, ".", ",")

VAR YoYTexto =
    FORMAT(
        [Crescimento YoY % Cartao],
        "+0.00%;-0.00%;0.0%"
    )

VAR YoYTextoBR =
    SUBSTITUTE(YoYTexto, ".", ",")

RETURN
    "Receita estável em ~R$ "
    & ReceitaTexto
    & " bi, mas crescendo anualmente em ("
    & YoYTextoBR
    & ")"
```

### Receita Premium + Electronics
```DAX
CALCULATE(
    [Receita Total],
    orders[category] IN {
        "Premium Lifestyle",
        "Electronics"
    }
)
```

### % Receita Premium + Electronics
```DAX
DIVIDE(
    [Receita Premium + Electronics],
    [Receita Total]
)
```

### Insight Composicao
```DAX
"Premium Lifestyle + Electronics representam "
& FORMAT([% Receita Premium + Electronics], "0%")
& " da receita."
```

### Narrativa Visao Executiva
```DAX
VAR ReceitaBi =
    SUBSTITUTE(
        FORMAT(DIVIDE([Receita Total], 1000000000), "0.00"),
        ".",
        ","
    )

VAR TicketTexto =
    FORMAT(
        [Ticket Médio],
        "#,##0"
    )

VAR PedidosTexto =
    FORMAT(
        [Total de Pedidos],
        "#,##0"
    )

VAR DescontoTexto =
    FORMAT(
        [Desconto Médio],
        "0.0%"
    )

VAR YoYTexto =
    SUBSTITUTE(
        FORMAT([Crescimento YoY % Cartao], "+0.0%;-0.0%;0.0%"),
        ".",
        ","
    )

RETURN
    "No período selecionado, a receita total alcançou R$ "
    & ReceitaBi
    & " bi, com ticket médio de R$ "
    & TicketTexto
    & " e "
    & PedidosTexto
    & " pedidos. O desconto médio foi de "
    & DescontoTexto
    & ", enquanto o crescimento YoY ficou em "
    & YoYTexto
    & ". A leitura geral indica receita estável, crescimento moderado e concentração relevante nas principais categorias."
```

### Média Crescimento MoM %
*Formato:* `0.00%;-0.00%;0.00%`

```DAX
AVERAGEX(
    FILTER(
        VALUES(Calendario[AnoMes]),
        NOT ISBLANK([Crescimento MoM %])
    ),
    [Crescimento MoM %]
)
```

### Ticket Médio Ótimo
```DAX
VAR TabelaFaixas =
    ADDCOLUMNS(
        ALLSELECTED(orders[discount_tier]),
        "@TicketMedio", [Ticket Médio]
    )

VAR MelhorFaixa =
    TOPN(
        1,
        TabelaFaixas,
        [@TicketMedio],
        DESC
    )

RETURN
    MAXX(
        MelhorFaixa,
        [@TicketMedio]
    )
```

### Top 2 categorias
*Formato:* `0.00%;-0.00%;0.00%`

```DAX
VAR tabela_categoria_receita =
    ADDCOLUMNS(
        ALLSELECTED(orders[category]),
        "@ReceitaCategoria", [Receita Total]
    )

VAR top2_categoria = 
    TOPN(
        2,
        tabela_categoria_receita,
        [@ReceitaCategoria],
        DESC
    )

VAR receita_top2 = 
    SUMX(
        top2_categoria,
        [@ReceitaCategoria]
    )

VAR receita_total_categorias =
    CALCULATE(
        [Receita Total],
        ALLSELECTED(orders[category])
    )

RETURN
    DIVIDE(
        receita_top2,
        receita_total_categorias
    )
```


## Pedidos/Unidade

### Total de Pedidos
*Formato:* `0`

```DAX
DISTINCTCOUNT(orders[order_id])
```

### Unidades Vendidas
*Formato:* `0`

```DAX
SUM(orders[units_sold])
```


## Desconto

### Desconto Médio
*Formato:* `0.00%;-0.00%;0.00%`

```DAX
AVERAGE(orders[discount_percent]) / 100
```

### Receita por Ponto de Desconto
```DAX
DIVIDE(
    [Receita Total],
    [Desconto Médio]
)
```

### Correlacao Desconto x Receita
```DAX
VAR T = ADDCOLUMNS(orders, "@d", orders[discount_percent], "@r", orders[revenue])
VAR N = COUNTROWS(T)
VAR MedD = AVERAGEX(T, [@d])
VAR MedR = AVERAGEX(T,[@r])
VAR Cov = SUMX(T,([@d] - MedD) * ([@r] - MedR))
VAR DesvD = SQRT(SUMX(T,([@d] - MedD)^ 2))
VAR DesvR = SQRT(SUMX (T,( [@r] - MedR)^ 2))
RETURN DIVIDE(Cov, DesvD *DesvR)
```

### Veredito Desconto
```DAX
VAR c = [Correlacao Desconto x Receita]
RETURN
    "Correlacao desconto x receita: " & FORMAT (c, "0,00") &
    " — " &
    SWITCH(TRUE(),
        ABS  (c) < 0.1, "praticamente nula: descontar mais NAO aumenta a receita.",
        c > 0,           "positiva fraca.",
        "negativa fraca."
    )
```

### Melhor Faixa Desconto
```DAX
VAR TabelaFaixas =
    ADDCOLUMNS(
        ALLSELECTED(orders[discount_tier]),
        "@TicketMedio", [Ticket Médio]
    )

VAR MelhorFaixa =
    TOPN(
        1,
        TabelaFaixas,
        [@TicketMedio],
        DESC
    )

RETURN
    MAXX(
        MelhorFaixa,
        orders[discount_tier]
    )
```

### Texto Melhor Faixa Desconto
```DAX
VAR Faixa =
    [Melhor Faixa Desconto]

RETURN
    SWITCH(
        TRUE(),
        Faixa = "Baixo (0-20%)", "0–20%",
        Faixa = "Médio (20-35%)", "20–35%",
        Faixa = "Alto (35-50%)", "35–50%",
        Faixa = "Agressivo (50-65%)", "50–65%",
        Faixa
    )
```

### Ticket Médio Melhor Faixa
```DAX
VAR TabelaFaixas =
    ADDCOLUMNS(
        ALLSELECTED(orders[discount_tier]),
        "@TicketMedio", [Ticket Médio]
    )

VAR MelhorFaixa =
    TOPN(
        1,
        TabelaFaixas,
        [@TicketMedio],
        DESC
    )

RETURN
    MAXX(
        MelhorFaixa,
        [@TicketMedio]
    )
```

### Ticket Médio Faixa Agressiva
```DAX
CALCULATE(
    [Ticket Médio],
    orders[discount_tier] = "Agressivo (50-65%)"
)
```

### Queda Agressivo vs Melhor Faixa %
```DAX
DIVIDE(
    [Ticket Médio Faixa Agressiva] - [Ticket Médio Melhor Faixa],
    [Ticket Médio Melhor Faixa]
)
```

### Insight Desconto
```DAX
VAR FaixaOtima =
    [Texto Melhor Faixa Desconto]

VAR FaixaOtimaOriginal =
    [Melhor Faixa Desconto]

VAR QuedaAgressivo =
    [Queda Agressivo vs Melhor Faixa %]

VAR QuedaTexto =
    FORMAT(
        ABS(QuedaAgressivo),
        "0.0%"
    )

RETURN
    IF(
        FaixaOtimaOriginal = "Agressivo (50-65%)",
        "A faixa agressiva apresenta o maior ticket médio. Ainda assim, o resultado deve ser avaliado junto a volume, margem e mix de categorias.",
        "A receita média por pedido cresce até a faixa "
            & FaixaOtima
            & " e cai quando a política se torna agressiva, com ticket "
            & QuedaTexto
            & " menor na faixa acima de 50%."
    )
```

### Insight Melhor Faixa
```DAX
VAR FaixaOtima =
    [Melhor Faixa Desconto]

RETURN
    "A faixa "
    & FaixaOtima
    & " concentra o melhor equilíbrio entre desconto e receita na maior parte das categorias."
```

### Titulo Desconto
```DAX
VAR FaixaOtima =
    [Melhor Faixa Desconto]

VAR QuedaAgressivo =
    FORMAT(
        ABS([Queda Agressivo vs Melhor Faixa %]),
        "0.00%"
    )

RETURN
    "Desconto tem limite: a faixa "
    & FaixaOtima
    & " maximiza o ticket, enquanto a política agressiva reduz a eficiência em "
    & QuedaAgressivo
```

### Melhor Faixa Valor
```DAX
VAR TabelaFaixas =
    ADDCOLUMNS(
        ALLSELECTED(DimDiscountTier),
        "@TicketMedio", [Ticket Médio]
    )

VAR TopFaixa =
    TOPN(
        1,
        TabelaFaixas,
        [@TicketMedio],
        DESC
    )

RETURN
    MAXX(
        TopFaixa,
        DimDiscountTier[Faixa]
    )
```


## Eventos

### Receita Festival
```DAX
CALCULATE(
    [Receita Total],
    orders[sales_event] == "Festival"
)
```

### Receita Normal
```DAX
CALCULATE(
    [Receita Total],
    orders[sales_event] == "Normal"
)
```

### Ticket Médio Festival
```DAX
CALCULATE(
    [Ticket Médio],
    orders[sales_event] == "Festival"
)
```

### Ticket Médio Normal
```DAX
CALCULATE(
    [Ticket Médio],
    orders[sales_event] == "Normal"
)
```

### Uplift Festival %
*Formato:* `0.00%;-0.00%;0.00%`

```DAX
DIVIDE(
    [Ticket Médio Festival] - [Ticket Médio Normal], 
    [Ticket Médio Normal]
)
```

### Desconto Médio Festival
```DAX
CALCULATE(
    [Desconto Médio],
    orders[sales_event] = "Festival"
)
```

### Desconto Médio Normal
```DAX
CALCULATE(
    [Desconto Médio],
    orders[sales_event] = "Normal"
)
```

### Uplift Festival
```DAX
[Ticket Médio Festival] - [Ticket Médio Normal]
```

### Titulo Eventos
```DAX
"Os eventos transformam desconto em receita: no Festival, o ticket sobe "
& FORMAT([Uplift Festival %], "+0.0%;-0.0%;0.0%")
```


## Segmentação

### Receita Mass
```DAX
CALCULATE(
    [Receita Total],
    orders[brand_type] = "Mass"
)
```

### Receita Premium
```DAX
CALCULATE(
    [Receita Total],
    orders[brand_type] = "Premium"
)
```

### Ticket Médio Mass
```DAX
CALCULATE(
    [Ticket Médio],
    orders[brand_type] = "Mass"
)
```

### Ticket Médio Premium
```DAX
CALCULATE(
    [Ticket Médio],
    orders[brand_type] = "Premium"
)
```

### Desconto Médio Mass
```DAX
CALCULATE(
    [Desconto Médio],
    orders[brand_type] = "Mass"
)
```

### Desconto Médio Premium
*Formato:* `0.00%;-0.00%;0.00%`

```DAX
CALCULATE(
    [Desconto Médio],
    orders[brand_type] = "Premium"
)
```

### Estados para 80% (Pareto)
*Formato:* `0`

```DAX
VAR Total = CALCULATE([Receita Total], ALLSELECTED(orders[state]))
VAR T     = ADDCOLUMNS(ALLSELECTED(orders[state]), "@rev", [Receita Total])
VAR Acum  =
    ADDCOLUMNS (
        T,
        "@antes",
        VAR atual = [@rev]
        RETURN SUMX(FILTER(T, [@rev] > atual ), [@rev])
    )
RETURN
    COUNTROWS(FILTER (Acum, [@antes] < 0.8 * Total ))
```

### Maior Estado
```DAX
VAR TopEstado =
    TOPN(
        1,
        ALLSELECTED(orders[state]),
        [Receita Total],
        DESC
    )

RETURN
    MAXX(
        TopEstado,
        orders[state]
    )
```

### Total Pedidos Premium
*Formato:* `0`

```DAX
CALCULATE(
    [Total de Pedidos],
    orders[brand_type] == "Premium"
)
```

### Total Pedidos Mass
*Formato:* `0`

```DAX
CALCULATE(
    [Total de Pedidos],
    orders[brand_type] == "Mass"
)
```

### DIF % Receita Premium x Mass
*Formato:* `0.00%;-0.00%;0.00%`

```DAX
DIVIDE(
    [Receita Premium] - [Receita Mass],
    [Receita Mass]
)
```

### DIF % ticket médio Premium x Mass
*Formato:* `0.00%;-0.00%;0.00%`

```DAX
DIVIDE(
    [Ticket Médio Premium] - [Ticket Médio Mass],
    [Ticket Médio Mass]
)
```

### DIF % Desconto Premium x Mass
*Formato:* `0.00%;-0.00%;0.00%`

```DAX
DIVIDE(
    [Desconto Médio Premium] - [Desconto Médio Mass],
    [Desconto Médio Mass]
)
```

### DIF % Tlt Pedidos Premium x Mass
*Formato:* `0.00%;-0.00%;0.00%`

```DAX
DIVIDE(
    [Total Pedidos Premium] -[Total Pedidos Mass],
    [Total Pedidos Mass]
)
```

### % Receita Premium
```DAX
DIVIDE(
    [Receita Premium],
    [Receita Total]
)
```

### Ranking % Premium Estado
*Formato:* `0`

```DAX
RANKX(
    ALLSELECTED(orders[state]),
    [% Receita Premium],
    ,
    DESC,
    DENSE
)
```

### Titulo Segmentacao
```DAX
VAR TicketPremium =
    FORMAT(
        DIVIDE([Ticket Médio Premium], 1000),
        "0.0"
    )

VAR DifDescontoPP =
    ([Desconto Médio Mass] - [Desconto Médio Premium]) * 100

VAR DifDescontoTexto =
    FORMAT(
        DifDescontoPP,
        "0.0"
    )

RETURN
    "Premium fatura R$ "
    & TicketPremium
    & " mil por pedido com "
    & DifDescontoTexto
    & " p.p. menos desconto que Mass."
```

### Narrativa Segmentacao
```DAX
VAR TicketPremium =
    DIVIDE([Ticket Médio Premium], 1000)

VAR TicketMass =
    DIVIDE([Ticket Médio Mass], 1000)

VAR DifTicket =
    DIVIDE(
        [Ticket Médio Premium] - [Ticket Médio Mass],
        [Ticket Médio Mass]
    )

VAR DescPremium =
    [Desconto Médio Premium]

VAR DescMass =
    [Desconto Médio Mass]

VAR DifDescontoPP =
    (DescMass - DescPremium) * 100

RETURN
    "No período selecionado, o segmento Premium apresenta ticket médio de R$ "
    & FORMAT(TicketPremium, "0.0")
    & " mil, "
    & FORMAT(DifTicket, "+0.0%;-0.0%;0.0%")
    & " acima do Mass, mesmo operando com "
    & FORMAT(DifDescontoPP, "0.0")
    & " p.p. menos desconto. A leitura indica maior eficiência de monetização no Premium: o segmento vende com menor pressão promocional e ainda sustenta ticket superior."
```


## Parâmetro What-If

### Desconto Simulado Valor
*Formato:* `0`

```DAX
SELECTEDVALUE('Par_Numérico | Simulação Desc'[Desconto Simulado])
```

