![cnpj-fmt para Ruby](https://br-utils.vercel.app/img/cover_cnpj-fmt.jpg)

> 🚀 **Suporte total ao [novo formato alfanumérico de CNPJ](https://github.com/user-attachments/files/23937961/calculodvcnpjalfanaumerico.pdf).**

> 🌎 [Access documentation in English](./README.md)

Utilitário em Ruby para formatar CNPJ (Cadastro Nacional da Pessoa Jurídica) como valor alfanumérico de 14 caracteres, com opções de máscara, escape HTML e codificação para URL.

## Recursos

- ✅ **CNPJ alfanumérico**: Suporte a CNPJ de 14 caracteres alfanuméricos (dígitos e letras, ex.: `RK0CMT3W000100`)
- ✅ **Entrada flexível**: Aceita `String` ou `Array` de strings; elementos do array são concatenados na ordem
- ✅ **Agnóstico ao formato**: Remove caracteres não alfanuméricos e converte letras para maiúsculas antes de formatar
- ✅ **Delimitadores personalizáveis**: `dot_key`, `slash_key` e `dash_key` podem ser vazios ou strings de um ou vários caracteres
- ✅ **Mascaramento**: Ocultação opcional de um intervalo de índices com string de substituição configurável (`hidden`, `hidden_key`, `hidden_start`, `hidden_end`)
- ✅ **Saída HTML e URL**: `escape` opcional (entidades HTML) e `encode` opcional (codificação tipo componente de URI, semelhante ao `encodeURIComponent` do JavaScript)
- ✅ **Erro de tamanho sem exceção**: Comprimento inválido após sanitização é tratado via `on_fail` (o padrão retorna string vazia)
- ✅ **Dependências mínimas**: Apenas [`br-utils-commons`](https://rubygems.org/gems/br-utils-commons)
- ✅ **Tratamento de erros**: Erros de uso da API vs erros de domínio, com o marcador `BrUtilsCommons::Error` para resgate em nível de biblioteca

## Instalação

Instale a gem diretamente:

```bash
gem install cnpj-fmt
```

Ou adicione ao seu `Gemfile` e execute `bundle install`:

```ruby
gem 'cnpj-fmt'
```

## Require

```ruby
require 'cnpj-fmt'
```

## Início rápido

```ruby
require 'cnpj-fmt'

formatter = CnpjFmt::CnpjFormatter.new

formatter.format('03603568000195')   # => "03.603.568/0001-95"
formatter.format('12ABC34500DE99')   # => "12.ABC.345/00DE-99"
formatter.format('RK0CMT3W000100')   # => "RK.0CM.T3W/0001-00"
```

Uso básico com o helper:

```ruby
require 'cnpj-fmt'

cnpj = '03603568000195'

CnpjFmt.cnpj_fmt(cnpj)                 # => "03.603.568/0001-95"
CnpjFmt.cnpj_fmt(cnpj, hidden: true)   # => "03.603.***/****-**"
CnpjFmt.cnpj_fmt(                      # => "03603568|0001_95"
  cnpj,
  dot_key: '',
  slash_key: '|',
  dash_key: '_'
)
```

## Utilização

Os pontos principais são a classe `CnpjFmt::CnpjFormatter`, a classe de opções `CnpjFmt::CnpjFormatterOptions` e o helper `CnpjFmt.cnpj_fmt`.

### `CnpjFmt::CnpjFormatter`

- **`initialize(options = nil, **keywords)`**: Opções padrão de formatação. Quando `options` é informado (uma instância de `CnpjFmt::CnpjFormatterOptions` ou um `Hash`) sozinho, ele determina as opções padrão; uma instância de `CnpjFmt::CnpjFormatterOptions` é armazenada por referência (alterações posteriores afetam chamadas futuras a `format` que não passarem opções por chamada), enquanto um `Hash` cria uma nova instância. Quando `options` é omitido (`nil`), as opções padrão são montadas exclusivamente a partir dos argumentos nomeados (`hidden:`, `hidden_key:`, `dot_key:`, …). Passar `options` junto com qualquer argumento nomeado não-`nil` lança `CnpjFmt::CnpjFormatterInvalidArgumentCombinationException` em vez de ignorar os keywords silenciosamente. Exemplo: `CnpjFmt::CnpjFormatter.new(hidden: true, slash_key: '|')`.
- **`options`**: Retorna o `CnpjFmt::CnpjFormatterOptions` da instância (o mesmo objeto usado internamente).
- **`format(cnpj_input, options = nil, **keywords)`**: Formata um valor CNPJ.

  A entrada é normalizada removendo caracteres não alfanuméricos e convertendo para maiúsculas. Se o comprimento após sanitização não for exatamente **14**, o callback **`on_fail`** é chamado com a entrada original e um `CnpjFmt::CnpjFormatterException` (`CnpjFmt::CnpjFormatterInputLengthException`); o valor de retorno do callback é o resultado (nada é lançado por comprimento).

  Se a entrada não for `String` nem `Array` de strings, é lançado **`CnpjFmt::CnpjFormatterInputTypeError`**.

  `options` por chamada e argumentos nomeados nunca são mesclados: um argumento `options` informado sozinho sobrescreve totalmente os padrões da instância nesta chamada; caso contrário, qualquer keyword informado sobrescreve os padrões da instância nesta chamada. Quando nenhum dos dois é informado, os padrões da instância são usados como estão. Os padrões da instância nunca são mutados por uma sobrescrita por chamada. Passar `options` junto com qualquer keyword não-`nil` lança `CnpjFmt::CnpjFormatterInvalidArgumentCombinationException`.

### `CnpjFmt::CnpjFormatterOptions`

Armazena todas as configurações do formatador, com validação e suporte a mesclagem. Expõe propriedades: `hidden`, `hidden_key`, `hidden_start`, `hidden_end`, `dot_key`, `slash_key`, `dash_key`, `escape`, `encode`, `on_fail`.

- **`initialize(options = nil, *extra_overrides, **keywords)`**: Opções padrão opcionais (`Hash` simples, instância de `CnpjFmt::CnpjFormatterOptions` ou argumentos nomeados), além de objetos extras de sobrescrita mesclados em ordem (as últimas sobrescritas prevalecem).
- **`all`**: Retorna uma cópia superficial em `Hash` de todas as opções atuais.
- **`copy`**: Retorna uma cópia superficial desta instância de opções.
- **`set(options)`**: Atualiza vários campos de uma vez; retorna `self`. Aceita um `Hash` ou outra instância de `CnpjFmt::CnpjFormatterOptions`. Valores `nil` explícitos na atualização mantêm o valor atual.
- **`set_hidden_range(hidden_start, hidden_end)`**: Valida índices em **`[0, 13]`** (inclusivos); se `hidden_start > hidden_end`, os valores são trocados. Argumentos `nil` usam os padrões (`DEFAULT_HIDDEN_START` / `DEFAULT_HIDDEN_END`).

**`hidden_start` / `hidden_end`**: Os índices referem-se à **string CNPJ normalizada de 14 caracteres** (antes de inserir pontuação). O intervalo inclusivo é substituído internamente por placeholders e depois por `hidden_key` (permite chaves com vários caracteres ou string vazia).

**Opções de chave** (`hidden_key`, `dot_key`, `slash_key`, `dash_key`): Devem ser strings e não podem conter caracteres em `CnpjFmt::CnpjFormatterOptions::DISALLOWED_KEY_CHARACTERS` (reservados para a lógica interna).

### Helper funcional

`CnpjFmt.cnpj_fmt` instancia um novo `CnpjFmt::CnpjFormatter` com os mesmos parâmetros do construtor e chama `format(cnpj_input)` uma vez. Passe argumentos nomeados **ou** um `Hash`/instância de `CnpjFmt::CnpjFormatterOptions` para as opções — não ambos (passar `options` com qualquer argumento nomeado não-`nil` lança `CnpjFmt::CnpjFormatterInvalidArgumentCombinationException`):

```ruby
require 'cnpj-fmt'

cnpj = '03603568000195'

CnpjFmt.cnpj_fmt(cnpj)                 # => "03.603.568/0001-95"
CnpjFmt.cnpj_fmt(cnpj, hidden: true)   # mascarado com padrões
CnpjFmt.cnpj_fmt(                      # => "03603568|0001_95"
  cnpj,
  dot_key: '',
  slash_key: '|',
  dash_key: '_'
)
CnpjFmt.cnpj_fmt(cnpj, {               # forma com Hash
  hidden: true,
  hidden_key: '#'
})
```

### Exemplos orientados a objeto

```ruby
require 'cnpj-fmt'

formatter = CnpjFmt::CnpjFormatter.new
cnpj = '03603568000195'

formatter.format(cnpj)   # => "03.603.568/0001-95"
formatter.format(        # => "03.603.###/####-##"
  cnpj,
  hidden: true,
  hidden_key: '#',
  hidden_start: 5,
  hidden_end: 13
)
```

Padrões na instância; sobrescritas por chamada:

```ruby
require 'cnpj-fmt'

formatter = CnpjFmt::CnpjFormatter.new(hidden: true)
cnpj = '03603568000195'

formatter.format(cnpj)                  # usa mascaramento da instância
formatter.format(cnpj, hidden: false)   # só nesta chamada: sem máscara
formatter.format(cnpj)                  # volta aos padrões da instância
```

Entrada alfanumérica e array:

```ruby
require 'cnpj-fmt'

formatter = CnpjFmt::CnpjFormatter.new

formatter.format('RK0CMT3W000100')   # => "RK.0CM.T3W/0001-00"
formatter.format([                   # => "RK.0CM.T3W/0001-00"
  'RK',
  '0CM',
  'T3W',
  '0001',
  '00'
])
```

### Formatos de entrada

**String:** Dígitos e/ou letras brutos, ou CNPJ já formatado (ex.: `12.345.678/0009-10`, `12.ABC.345/00DE-99`). Caracteres não alfanuméricos são removidos; letras minúsculas viram maiúsculas.

**Array de strings:** Cada elemento deve ser `String`; os valores são concatenados (ex.: por dígito, segmentos agrupados ou misturados com pontuação — tudo é removido na normalização). Elementos que não sejam string não são permitidos.

### Opções de formatação

| Parâmetro | Tipo | Padrão | Descrição |
|-----------|------|---------|-------------|
| `hidden` | `Boolean`, `nil` | `false` | Se truthy, substitui o intervalo inclusivo `[hidden_start, hidden_end]` na string normalizada de 14 caracteres antes de aplicar pontuação |
| `hidden_key` | `String`, `nil` | `'*'` | Substituição de cada posição oculta (pode ter vários caracteres ou ser vazia); não pode usar caracteres proibidos nas chaves |
| `hidden_start` | `Integer`, `nil` | `5` | Índice inicial `0`–`13` (inclusivo) |
| `hidden_end` | `Integer`, `nil` | `13` | Índice final `0`–`13` (inclusivo); se `hidden_start > hidden_end`, são trocados |
| `dot_key` | `String`, `nil` | `'.'` | Separador entre grupos `XX` / `XXX` / `XXX` |
| `slash_key` | `String`, `nil` | `'/'` | Separador antes do bloco da filial |
| `dash_key` | `String`, `nil` | `'-'` | Separador antes dos dois últimos caracteres |
| `escape` | `Boolean`, `nil` | `false` | Se truthy, escapa HTML na string final |
| `encode` | `Boolean`, `nil` | `false` | Se truthy, codifica a string final para URL (semelhante a `encodeURIComponent`) |
| `on_fail` | `Proc`, `nil` | veja abaixo | `(value, error) -> String` — usado quando o comprimento sanitizado ≠ 14 |

O **`on_fail`** padrão retorna string vazia. Assinatura: `(original_input, error) -> String`, onde `error` é um **`CnpjFmt::CnpjFormatterException`** (atualmente um `CnpjFmt::CnpjFormatterInputLengthException` com `actual_input`, `evaluated_input`, `expected_length`). O valor de retorno do callback deve ser `String`; caso contrário, é lançado **`CnpjFmt::CnpjFormatterOptionsTypeError`**.

Exemplo com todas as opções:

```ruby
require 'cnpj-fmt'

cnpj = '03603568000195'

CnpjFmt.cnpj_fmt(
  cnpj,
  hidden: true,
  hidden_key: '#',
  hidden_start: 5,
  hidden_end: 11,
  dot_key: ' ',
  slash_key: '|',
  dash_key: '_-_',
  escape: true,
  encode: true,
  on_fail: ->(value, _error) { value.to_s }
)
```

### Tratamento de erros

Os erros se dividem em duas categorias:

| Categoria | Significado |
|---|---|
| **Uso incorreto da API** | O chamador invocou a biblioteca incorretamente (tipo errado ou combinação inválida de argumentos). |
| **Erro de domínio** | A chamada foi estruturalmente correta, mas um valor viola uma regra de negócio (comprimento, faixa, validação). |

Todo erro customizado inclui o módulo marcador compartilhado `BrUtilsCommons::Error`. Erros de tipo descendem de `BrUtilsCommons::BrUtilsTypeError` (`TypeError`) pela base `*TypeError` deste pacote; erros de domínio descendem de `BrUtilsCommons::BrUtilsException` (`RangeError`) pela base `*Exception` deste pacote; erros de combinação de argumentos descendem diretamente de `BrUtilsCommons::BrUtilsArgumentError` (`ArgumentError`).

#### Resumo

| Class | Herda de | Categoria | Condição de disparo |
|---|---|---|---|
| `CnpjFmt::CnpjFormatterInputTypeError` | `CnpjFmt::CnpjFormatterTypeError < TypeError` (+ `include BrUtilsCommons::Error`) | Uso incorreto da API | Lançado quando a entrada de CNPJ não é uma `String` ou um `Array` de strings. |
| `CnpjFmt::CnpjFormatterInvalidArgumentCombinationException` | `BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (+ `include BrUtilsCommons::Error`) | Uso incorreto da API | Lançado quando os pontos de entrada do formatador CnpjFmt recebem tanto uma instância/Hash de opções quanto qualquer argumento nomeado não `nil`. |
| `CnpjFmt::CnpjFormatterOptionsTypeError` | `CnpjFmt::CnpjFormatterTypeError < TypeError` (+ `include BrUtilsCommons::Error`) | Uso incorreto da API | Lançado quando uma opção de formatação de CNPJ ou o resultado do callback `on_fail` tem um tipo inválido. |
| `CnpjFmt::CnpjFormatterInputLengthException` | `CnpjFmt::CnpjFormatterException < RangeError` (+ `include BrUtilsCommons::Error`) | Erro de domínio | Construído (não lançado) quando a entrada de CNPJ saneada não contém exatamente 14 caracteres e então passado para `on_fail`. |
| `CnpjFmt::CnpjFormatterOptionsForbiddenKeyCharacterException` | `CnpjFmt::CnpjFormatterException < RangeError` (+ `include BrUtilsCommons::Error`) | Erro de domínio | Lançado quando uma opção de chave de formatação de CNPJ contém um caractere não permitido. |
| `CnpjFmt::CnpjFormatterOptionsHiddenRangeInvalidException` | `CnpjFmt::CnpjFormatterException < RangeError` (+ `include BrUtilsCommons::Error`) | Erro de domínio | Lançado quando `hidden_start` ou `hidden_end` fica fora da faixa válida de índices `0`–`13` para formatação de CNPJ. |

#### `BrUtilsCommons::Error` (módulo marcador)

- **Herança:** módulo marcador incluído em todo erro da biblioteca via `include` (não é uma classe).
- **Categoria:** N/A (apenas alvo de captura) — não é um modo de falha por si só.
- **Quando é lançado:** Nunca lançado diretamente; incluído em todo erro customizado que a biblioteca lança ou constrói para `on_fail`.
- **Exemplo:** N/A
- **Como capturar:**

```ruby
rescue BrUtilsCommons::Error
  # todo erro customizado de qualquer pacote BR Utils
```

#### `CnpjFmt::CnpjFormatterException`

- **Herança:** `CnpjFmt::CnpjFormatterException < BrUtilsCommons::CnpjUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Erro de domínio — ancestral para todas as falhas de domínio de `cnpj-fmt`.
- **Quando é lançado:** Não é lançado diretamente; prefira lançar ou construir uma subclasse folha.
- **Exemplo:** Prefira uma subclasse folha concreta em vez de lançar `CnpjFmt::CnpjFormatterException` diretamente.
- **Como capturar:**

```ruby
rescue CnpjFmt::CnpjFormatterException
  # toda falha de domínio deste pacote
```

#### `CnpjFmt::CnpjFormatterTypeError`

- **Herança:** `CnpjFmt::CnpjFormatterTypeError < BrUtilsCommons::CnpjUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — ancestral para violações de contrato de tipo.
- **Quando é lançado:** Não é lançado diretamente; prefira lançar uma subclasse folha.
- **Exemplo:** Prefira as subclasses folha de `CnpjFmt::CnpjFormatterTypeError` em vez de lançar `CnpjFmt::CnpjFormatterTypeError` diretamente.
- **Como capturar:**

```ruby
rescue CnpjFmt::CnpjFormatterTypeError
  # toda violação de contrato de tipo deste pacote
```

#### `BrUtilsCommons::BrUtilsArgumentError`

- **Herança:** `BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — ancestral compartilhado de todo erro de combinação inválida de argumentos entre pacotes BR Utils.
- **Quando é lançado:** Não é lançado diretamente; prefira lançar uma folha concreta `*InvalidArgumentCombinationException`.
- **Exemplo:** Prefira uma folha concreta em vez de lançar `BrUtilsCommons::BrUtilsArgumentError` diretamente.
- **Como capturar:**

```ruby
rescue BrUtilsCommons::BrUtilsArgumentError
  # todo erro de combinação inválida de argumentos entre pacotes BR Utils
```

#### `CnpjFmt::CnpjFormatterInputTypeError`

- **Herança:** `CnpjFmt::CnpjFormatterInputTypeError < CnpjFmt::CnpjFormatterTypeError < BrUtilsCommons::CnpjUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — o chamador passou um valor de tipo incorreto.
- **Quando é lançado:** Lançado quando a entrada de CNPJ não é uma `String` ou um `Array` de strings.
- **Exemplo:**

```ruby
CnpjFmt.cnpj_fmt(12_345)   # raises CnpjFmt::CnpjFormatterInputTypeError
```

- **Como capturar:**

```ruby
rescue CnpjFmt::CnpjFormatterInputTypeError
  # exatamente este modo de falha

rescue CnpjFmt::CnpjFormatterTypeError
  # ancestral mais amplo que cobre esta família
```

#### `CnpjFmt::CnpjFormatterInvalidArgumentCombinationException`

- **Herança:** `CnpjFmt::CnpjFormatterInvalidArgumentCombinationException < BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — o chamador misturou padrões de argumentos mutuamente exclusivos.
- **Quando é lançado:** Lançado quando os pontos de entrada do formatador CnpjFmt recebem tanto uma instância/Hash de opções quanto qualquer argumento nomeado não `nil`.
- **Exemplo:**

```ruby
CnpjFmt::CnpjFormatter.new({ hidden: true }, slash_key: '|')   # raises CnpjFmt::CnpjFormatterInvalidArgumentCombinationException
```

- **Como capturar:**

```ruby
rescue CnpjFmt::CnpjFormatterInvalidArgumentCombinationException
  # exatamente este modo de falha

rescue BrUtilsCommons::BrUtilsArgumentError
  # ancestral mais amplo que cobre esta família
```

#### `CnpjFmt::CnpjFormatterOptionsTypeError`

- **Herança:** `CnpjFmt::CnpjFormatterOptionsTypeError < CnpjFmt::CnpjFormatterTypeError < BrUtilsCommons::CnpjUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — o chamador passou um valor de tipo incorreto.
- **Quando é lançado:** Lançado quando uma opção de formatação de CNPJ ou o resultado do callback `on_fail` tem um tipo inválido.
- **Exemplo:**

```ruby
CnpjFmt.cnpj_fmt('12345678000910', hidden: nil)   # raises CnpjFmt::CnpjFormatterOptionsTypeError
```

- **Como capturar:**

```ruby
rescue CnpjFmt::CnpjFormatterOptionsTypeError
  # exatamente este modo de falha

rescue CnpjFmt::CnpjFormatterTypeError
  # ancestral mais amplo que cobre esta família
```

#### `CnpjFmt::CnpjFormatterInputLengthException`

- **Herança:** `CnpjFmt::CnpjFormatterInputLengthException < CnpjFmt::CnpjFormatterException < BrUtilsCommons::CnpjUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Erro de domínio — o comprimento de uma string ou coleção viola uma regra de negócio.
- **Quando é construído:** Construído (não lançado) quando a entrada de CNPJ saneada não contém exatamente 14 caracteres e então passado para `on_fail`.
- **Exemplo:**

```ruby
CnpjFmt::CnpjFormatter.new.format(
  'short',
  on_fail: ->(_value, error) {
    error   # => #<CnpjFmt::CnpjFormatterInputLengthException ...> (a CnpjFmt::CnpjFormatterException)
    'invalid'
  }
)   # => "invalid"
```

- **Como capturar / tratar:**

```ruby
rescue CnpjFmt::CnpjFormatterInputLengthException
  # exatamente este modo de falha

rescue CnpjFmt::CnpjFormatterException
  # ancestral mais amplo que cobre esta família
```

#### `CnpjFmt::CnpjFormatterOptionsForbiddenKeyCharacterException`

- **Herança:** `CnpjFmt::CnpjFormatterOptionsForbiddenKeyCharacterException < CnpjFmt::CnpjFormatterException < BrUtilsCommons::CnpjUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Erro de domínio — uma opção de chave contém um caractere não permitido na formatação ().
- **Quando é lançado:** Lançado quando uma opção de chave de formatação de CNPJ contém um caractere não permitido.
- **Exemplo:**

```ruby
CnpjFmt.cnpj_fmt('12345678000910', dot_key: 'å')   # raises CnpjFmt::CnpjFormatterOptionsForbiddenKeyCharacterException
```

- **Como capturar:**

```ruby
rescue CnpjFmt::CnpjFormatterOptionsForbiddenKeyCharacterException
  # exatamente este modo de falha

rescue CnpjFmt::CnpjFormatterException
  # ancestral mais amplo que cobre esta família
```

#### `CnpjFmt::CnpjFormatterOptionsHiddenRangeInvalidException`

- **Herança:** `CnpjFmt::CnpjFormatterOptionsHiddenRangeInvalidException < CnpjFmt::CnpjFormatterException < BrUtilsCommons::CnpjUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Erro de domínio — uma opção numérica está fora de uma faixa de domínio aceita.
- **Quando é lançado:** Lançado quando `hidden_start` ou `hidden_end` fica fora da faixa válida de índices `0`–`13` para formatação de CNPJ.
- **Exemplo:**

```ruby
CnpjFmt.cnpj_fmt('12345678000910', hidden_start: -1)   # raises CnpjFmt::CnpjFormatterOptionsHiddenRangeInvalidException
```

- **Como capturar:**

```ruby
rescue CnpjFmt::CnpjFormatterOptionsHiddenRangeInvalidException
  # exatamente este modo de falha

rescue CnpjFmt::CnpjFormatterException
  # ancestral mais amplo que cobre esta família
```

#### Granularidade de captura

Cada nível é mostrado como um exemplo independente (não os combine em uma única escada de `rescue` — um tratamento nativo amplo tornaria cláusulas mais estreitas inalcançáveis).

```ruby
require 'cnpj-fmt'

# 1) Classe nativa — captura erros de uso incorreto desse tipo, inclusive erros de fora da biblioteca.
begin
  CnpjFmt.cnpj_fmt(12_345)
rescue TypeError
  # `CnpjFmt::CnpjFormatterInputTypeError`, `CnpjFmt::CnpjFormatterOptionsTypeError` e qualquer outro TypeError (da biblioteca ou não)
end
```

```ruby
require 'cnpj-fmt'

# 1) Classe nativa — captura erros de uso incorreto desse tipo, inclusive erros de fora da biblioteca.
begin
  CnpjFmt::CnpjFormatter.new({ hidden: true }, slash_key: '|')
rescue ArgumentError
  # `CnpjFmt::CnpjFormatterInvalidArgumentCombinationException` e qualquer outro ArgumentError (da biblioteca ou não)
end
```

```ruby
require 'cnpj-fmt'

# 1) Classe nativa — captura erros de domínio desse tipo, inclusive erros de fora da biblioteca.
begin
  CnpjFmt.cnpj_fmt('12345678000910', dot_key: 'å')
rescue RangeError
  # `CnpjFmt::CnpjFormatterInputLengthException`, `CnpjFmt::CnpjFormatterOptionsForbiddenKeyCharacterException`, `CnpjFmt::CnpjFormatterOptionsHiddenRangeInvalidException` e qualquer outro RangeError (da biblioteca ou não)
end
```

```ruby
require 'cnpj-fmt'

# 2) Ancestral de domínio do pacote — captura todas as violações de regra de negócio deste pacote.
begin
  CnpjFmt.cnpj_fmt('12345678000910', dot_key: 'å')
rescue CnpjFmt::CnpjFormatterException
  # `CnpjFmt::CnpjFormatterInputLengthException`, `CnpjFmt::CnpjFormatterOptionsForbiddenKeyCharacterException`, `CnpjFmt::CnpjFormatterOptionsHiddenRangeInvalidException`, e outras folhas de domínio deste pacote
end
```

```ruby
require 'cnpj-fmt'

# 3) BrUtilsCommons::Error — captura tudo que qualquer pacote BR Utils lança, independente da ancestralidade nativa.
begin
  CnpjFmt.cnpj_fmt(12_345)
rescue BrUtilsCommons::Error
  # todo erro customizado que inclui BrUtilsCommons::Error
end
```

```ruby
require 'cnpj-fmt'

# 4) Classe folha específica — captura apenas aquele modo de falha exato.
begin
  CnpjFmt.cnpj_fmt(12_345)
rescue CnpjFmt::CnpjFormatterInputTypeError
  # apenas CnpjFmt::CnpjFormatterInputTypeError
end
```

#### Atributos notáveis

Atributos estruturados em erros lançados ou construídos:

- `CnpjFmt::CnpjFormatterInputLengthException`: `actual_input`, `evaluated_input`, `expected_length`
- `CnpjFmt::CnpjFormatterInputTypeError`: `actual_input`, `actual_type`, `expected_type`
- `CnpjFmt::CnpjFormatterOptionsForbiddenKeyCharacterException`: `option_name`, `actual_input`, `forbidden_characters`
- `CnpjFmt::CnpjFormatterOptionsHiddenRangeInvalidException`: `option_name`, `actual_input`, `min_expected_value`, `max_expected_value`
- `CnpjFmt::CnpjFormatterOptionsTypeError`: `option_name`, `actual_input`, `actual_type`, `expected_type`

## API

### Exportações

Após `require 'cnpj-fmt'`:

- **`CnpjFmt.cnpj_fmt`**: `(cnpj_input, options = nil, **keywords) -> String` — helper de conveniência.
- **`CnpjFmt::CnpjFormatter`**: Classe para formatar CNPJ com opções padrão opcionais; aceita `String` ou `Array<String>` em `format`.
- **`CnpjFmt::CnpjFormatterOptions`**: Classe que armazena opções; suporta mesclagem via construtor, `set` e argumentos nomeados.
- **`CnpjFmt::CNPJ_LENGTH`**: `14` (constante).
- **`CnpjFmt::VERSION`**: string de versão da gem.
- **Predicado de tipo**: `CnpjFmt::CnpjInput` — `CnpjFmt::CnpjInput.accept?(value)` / `CnpjFmt::CnpjInput === value` é verdadeiro apenas para `String` ou `Array<String>`.
- **Erros**: `BrUtilsCommons::Error`, `CnpjFmt::CnpjFormatterException`, `CnpjFmt::CnpjFormatterInvalidArgumentCombinationException`, `CnpjFmt::CnpjFormatterInputTypeError`/`CnpjFmt::CnpjFormatterOptionsTypeError`, `CnpjFmt::CnpjFormatterInputLengthException`, `CnpjFmt::CnpjFormatterOptionsHiddenRangeInvalidException`, `CnpjFmt::CnpjFormatterOptionsForbiddenKeyCharacterException`.

### Outros recursos disponíveis

- **`CnpjFmt::CnpjFormatterOptions::CNPJ_LENGTH`**: `14`.
- **`CnpjFmt::CnpjFormatterOptions::DISALLOWED_KEY_CHARACTERS`**: Caracteres proibidos em `hidden_key`, `dot_key`, `slash_key`, `dash_key`.
- **`CnpjFmt::CnpjFormatterOptions::DEFAULT_*`**: Valores padrão de cada opção.
- **`CnpjFmt::CnpjFormatterOptions.default_on_fail`**: Callback padrão compartilhado para falhas.

## Contribuição e suporte

Contribuições são bem-vindas! Consulte as [Diretrizes de contribuição](https://github.com/LacusSolutions/br-utils-ruby/blob/main/CONTRIBUTING.md). Se este projeto for útil para você, considere:

- ⭐ Dar uma estrela ao repositório
- 🤝 Contribuir com o código
- 💡 [Sugerir novos recursos](https://github.com/LacusSolutions/br-utils-ruby/issues)
- 🐛 [Reportar bugs](https://github.com/LacusSolutions/br-utils-ruby/issues)

## Licença

Este projeto está licenciado sob a MIT License — consulte o arquivo [LICENSE](https://github.com/LacusSolutions/br-utils-ruby/blob/main/LICENSE).

## Changelog

Consulte o [CHANGELOG](./CHANGELOG.md) para histórico de versões e alterações.

---

Feito com ❤️ por [Lacus Solutions](https://github.com/LacusSolutions)
