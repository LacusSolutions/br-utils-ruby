![cpf-fmt para Ruby](https://br-utils.vercel.app/img/cover_cpf-fmt.jpg)

> 🌎 [Access documentation in English](./README.md)

Utilitário em Ruby para formatar CPF (Cadastro de Pessoas Físicas) como valor numérico de 11 dígitos, com opções de máscara, escape HTML e codificação para URL.

## Recursos

- ✅ **Entrada flexível**: Aceita `String` ou `Array` de strings; elementos do array são concatenados na ordem
- ✅ **Agnóstico ao formato**: Remove caracteres não numéricos antes de formatar (letras e pontuação são descartados)
- ✅ **Delimitadores personalizáveis**: `dot_key` e `dash_key` podem ser vazios ou strings de um ou vários caracteres
- ✅ **Mascaramento**: Ocultação opcional de um intervalo de índices com string de substituição configurável (`hidden`, `hidden_key`, `hidden_start`, `hidden_end`)
- ✅ **Saída HTML e URL**: `escape` opcional (entidades HTML) e `encode` opcional (codificação tipo componente de URI, semelhante ao `encodeURIComponent` do JavaScript)
- ✅ **Erro de tamanho sem exceção**: Comprimento inválido após sanitização é tratado via `on_fail` (o padrão retorna string vazia)
- ✅ **Dependências mínimas**: Apenas [`br-utils-commons`](https://rubygems.org/gems/br-utils-commons)
- ✅ **Tratamento de erros**: Erros de uso da API vs erros de domínio, com o marcador `BrUtilsCommons::Error` para resgate em nível de biblioteca

## Instalação

Instale a gem diretamente:

```bash
gem install cpf-fmt
```

Ou adicione ao seu `Gemfile` e execute `bundle install`:

```ruby
gem 'cpf-fmt'
```

## Require

```ruby
require 'cpf-fmt'
```

## Início rápido

```ruby
require 'cpf-fmt'

formatter = CpfFmt::CpfFormatter.new

formatter.format('03603568195')      # => "036.035.681-95"
formatter.format('123.456.789-10')   # => "123.456.789-10"
formatter.format('12345678910')      # => "123.456.789-10"
```

Uso básico com o helper:

```ruby
require 'cpf-fmt'

cpf = '03603568195'

CpfFmt.cpf_fmt(cpf)                  # => "036.035.681-95"
CpfFmt.cpf_fmt(cpf, hidden: true)    # => "036.***.***-**"
CpfFmt.cpf_fmt(                      # => "036035681_95"
  cpf,
  dot_key: '',
  dash_key: '_'
)
```

## Utilização

Os pontos principais são a classe `CpfFmt::CpfFormatter`, a classe de opções `CpfFmt::CpfFormatterOptions` e o helper `CpfFmt.cpf_fmt`.

### `CpfFmt::CpfFormatter`

- **`initialize(options = nil, **keywords)`**: Opções padrão de formatação. Quando `options` é informado (uma instância de `CpfFmt::CpfFormatterOptions` ou um `Hash`) sozinho, ele determina as opções padrão; uma instância de `CpfFmt::CpfFormatterOptions` é armazenada por referência (alterações posteriores afetam chamadas futuras a `format` que não passarem opções por chamada), enquanto um `Hash` cria uma nova instância. Quando `options` é omitido (`nil`), as opções padrão são montadas exclusivamente a partir dos argumentos nomeados (`hidden:`, `hidden_key:`, `dot_key:`, …). Passar `options` junto com qualquer argumento nomeado não-`nil` lança `CpfFmt::CpfFormatterInvalidArgumentCombinationException` em vez de ignorar os keywords silenciosamente. Exemplo: `CpfFmt::CpfFormatter.new(hidden: true, dash_key: '_')`.
- **`options`**: Retorna o `CpfFmt::CpfFormatterOptions` da instância (o mesmo objeto usado internamente).
- **`format(cpf_input, options = nil, **keywords)`**: Formata um valor CPF.

  A entrada é normalizada removendo caracteres não numéricos. Se o comprimento após sanitização não for exatamente **11**, o callback **`on_fail`** é chamado com a entrada original e um `CpfFmt::CpfFormatterException` (`CpfFmt::CpfFormatterInputLengthException`); o valor de retorno do callback é o resultado (nada é lançado por comprimento).

  Se a entrada não for `String` nem `Array` de strings, é lançado **`CpfFmt::CpfFormatterInputTypeError`**.

  `options` por chamada e argumentos nomeados nunca são mesclados: um argumento `options` informado sozinho sobrescreve totalmente os padrões da instância nesta chamada; caso contrário, qualquer keyword informado sobrescreve os padrões da instância nesta chamada. Quando nenhum dos dois é informado, os padrões da instância são usados como estão. Os padrões da instância nunca são mutados por uma sobrescrita por chamada. Passar `options` junto com qualquer keyword não-`nil` lança `CpfFmt::CpfFormatterInvalidArgumentCombinationException`.

### `CpfFmt::CpfFormatterOptions`

Armazena todas as configurações do formatador, com validação e suporte a mesclagem. Expõe propriedades: `hidden`, `hidden_key`, `hidden_start`, `hidden_end`, `dot_key`, `dash_key`, `escape`, `encode`, `on_fail`.

- **`initialize(options = nil, *extra_overrides, **keywords)`**: Opções padrão opcionais (`Hash` simples, instância de `CpfFmt::CpfFormatterOptions` ou argumentos nomeados), além de objetos extras de sobrescrita mesclados em ordem (as últimas sobrescritas prevalecem).
- **`all`**: Retorna uma cópia superficial em `Hash` de todas as opções atuais.
- **`copy`**: Retorna uma cópia superficial desta instância de opções.
- **`set(options)`**: Atualiza vários campos de uma vez; retorna `self`. Aceita um `Hash` ou outra instância de `CpfFmt::CpfFormatterOptions`. Valores `nil` explícitos na atualização mantêm o valor atual.
- **`set_hidden_range(hidden_start, hidden_end)`**: Valida índices em **`[0, 10]`** (inclusivos); se `hidden_start > hidden_end`, os valores são trocados. Argumentos `nil` usam os padrões (`DEFAULT_HIDDEN_START` / `DEFAULT_HIDDEN_END`).

**`hidden_start` / `hidden_end`**: Os índices referem-se à **string CPF normalizada de 11 dígitos** (antes de inserir pontuação). O intervalo inclusivo é substituído internamente por placeholders e depois por `hidden_key` (permite chaves com vários caracteres ou string vazia).

**Opções de chave** (`hidden_key`, `dot_key`, `dash_key`): Devem ser strings e não podem conter caracteres em `CpfFmt::CpfFormatterOptions::DISALLOWED_KEY_CHARACTERS` (reservados para a lógica interna).

### Helper funcional

`CpfFmt.cpf_fmt` instancia um novo `CpfFmt::CpfFormatter` com os mesmos parâmetros do construtor e chama `format(cpf_input)` uma vez. Passe argumentos nomeados **ou** um `Hash`/instância de `CpfFmt::CpfFormatterOptions` para as opções — não ambos (passar `options` com qualquer argumento nomeado não-`nil` lança `CpfFmt::CpfFormatterInvalidArgumentCombinationException`):

```ruby
require 'cpf-fmt'

cpf = '03603568195'

CpfFmt.cpf_fmt(cpf)                 # => "036.035.681-95"
CpfFmt.cpf_fmt(cpf, hidden: true)   # mascarado com padrões
CpfFmt.cpf_fmt(                     # => "036035681_95"
  cpf,
  dot_key: '',
  dash_key: '_'
)
CpfFmt.cpf_fmt(cpf, {               # forma com Hash
  hidden: true,
  hidden_key: '#'
})
```

### Exemplos orientados a objeto

```ruby
require 'cpf-fmt'

formatter = CpfFmt::CpfFormatter.new
cpf = '12345678910'

formatter.format(cpf)   # => "123.456.789-10"
formatter.format(       # => "123.###.###-##"
  cpf,
  hidden: true,
  hidden_key: '#',
  hidden_start: 3,
  hidden_end: 10
)
```

Padrões na instância; sobrescritas por chamada:

```ruby
require 'cpf-fmt'

formatter = CpfFmt::CpfFormatter.new(hidden: true)
cpf = '12345678910'

formatter.format(cpf)                  # usa mascaramento da instância
formatter.format(cpf, hidden: false)   # só nesta chamada: sem máscara
formatter.format(cpf)                  # volta aos padrões da instância
```

Entrada em array:

```ruby
require 'cpf-fmt'

formatter = CpfFmt::CpfFormatter.new

formatter.format([   # => "123.456.789-10"
  '123',
  '456',
  '789',
  '10'
])
```

### Formatos de entrada

**String:** Dígitos brutos ou CPF já formatado (ex.: `123.456.789-10`, `123 456 789 10`). Caracteres não numéricos são removidos; zeros à esquerda são preservados.

**Array de strings:** Cada elemento deve ser `String`; os valores são concatenados (ex.: por dígito, segmentos agrupados ou misturados com pontuação — tudo que não for dígito é removido na normalização). Elementos que não sejam string não são permitidos.

### Opções de formatação

| Parâmetro | Tipo | Padrão | Descrição |
|-----------|------|---------|-------------|
| `hidden` | `Boolean`, `nil` | `false` | Se truthy, substitui o intervalo inclusivo `[hidden_start, hidden_end]` na string normalizada de 11 dígitos antes de aplicar pontuação |
| `hidden_key` | `String`, `nil` | `'*'` | Substituição de cada posição oculta (pode ter vários caracteres ou ser vazia); não pode usar caracteres proibidos nas chaves |
| `hidden_start` | `Integer`, `nil` | `3` | Índice inicial `0`–`10` (inclusivo) |
| `hidden_end` | `Integer`, `nil` | `10` | Índice final `0`–`10` (inclusivo); se `hidden_start > hidden_end`, são trocados |
| `dot_key` | `String`, `nil` | `'.'` | Separador após o 3º e o 6º dígitos |
| `dash_key` | `String`, `nil` | `'-'` | Separador após o 9º dígito |
| `escape` | `Boolean`, `nil` | `false` | Se truthy, escapa HTML na string final |
| `encode` | `Boolean`, `nil` | `false` | Se truthy, codifica a string final para URL (semelhante a `encodeURIComponent`) |
| `on_fail` | `Proc`, `nil` | veja abaixo | `(value, error) -> String` — usado quando o comprimento sanitizado ≠ 11 |

O **`on_fail`** padrão retorna string vazia. Assinatura: `(original_input, error) -> String`, onde `error` é um **`CpfFmt::CpfFormatterException`** (atualmente um `CpfFmt::CpfFormatterInputLengthException` com `actual_input`, `evaluated_input`, `expected_length`). O valor de retorno do callback deve ser `String`; caso contrário, é lançado **`CpfFmt::CpfFormatterOptionsTypeError`**.

Exemplo com todas as opções:

```ruby
require 'cpf-fmt'

cpf = '12345678910'

CpfFmt.cpf_fmt(
  cpf,
  hidden: true,
  hidden_key: '#',
  hidden_start: 3,
  hidden_end: 9,
  dot_key: ' ',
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
| `CpfFmt::CpfFormatterInputTypeError` | `CpfFmt::CpfFormatterTypeError < TypeError` (+ `include BrUtilsCommons::Error`) | Uso incorreto da API | Lançado quando a entrada de CPF não é uma `String` ou um `Array` de strings. |
| `CpfFmt::CpfFormatterInvalidArgumentCombinationException` | `BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (+ `include BrUtilsCommons::Error`) | Uso incorreto da API | Lançado quando os pontos de entrada do formatador CpfFmt recebem tanto uma instância/Hash de opções quanto qualquer argumento nomeado não `nil`. |
| `CpfFmt::CpfFormatterOptionsTypeError` | `CpfFmt::CpfFormatterTypeError < TypeError` (+ `include BrUtilsCommons::Error`) | Uso incorreto da API | Lançado quando uma opção de formatação de CPF ou o resultado do callback `on_fail` tem um tipo inválido. |
| `CpfFmt::CpfFormatterInputLengthException` | `CpfFmt::CpfFormatterException < RangeError` (+ `include BrUtilsCommons::Error`) | Erro de domínio | Construído (não lançado) quando a entrada de CPF saneada não contém exatamente 11 caracteres e então passado para `on_fail`. |
| `CpfFmt::CpfFormatterOptionsForbiddenKeyCharacterException` | `CpfFmt::CpfFormatterException < RangeError` (+ `include BrUtilsCommons::Error`) | Erro de domínio | Lançado quando uma opção de chave de formatação de CPF contém um caractere não permitido. |
| `CpfFmt::CpfFormatterOptionsHiddenRangeInvalidException` | `CpfFmt::CpfFormatterException < RangeError` (+ `include BrUtilsCommons::Error`) | Erro de domínio | Lançado quando `hidden_start` ou `hidden_end` fica fora da faixa válida de índices `0`–`10` para formatação de CPF. |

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

#### `CpfFmt::CpfFormatterException`

- **Herança:** `CpfFmt::CpfFormatterException < BrUtilsCommons::CpfUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Erro de domínio — ancestral para todas as falhas de domínio de `cpf-fmt`.
- **Quando é lançado:** Não é lançado diretamente; prefira lançar ou construir uma subclasse folha.
- **Exemplo:** Prefira uma subclasse folha concreta em vez de lançar `CpfFmt::CpfFormatterException` diretamente.
- **Como capturar:**

```ruby
rescue CpfFmt::CpfFormatterException
  # toda falha de domínio deste pacote
```

#### `CpfFmt::CpfFormatterTypeError`

- **Herança:** `CpfFmt::CpfFormatterTypeError < BrUtilsCommons::CpfUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — ancestral para violações de contrato de tipo.
- **Quando é lançado:** Não é lançado diretamente; prefira lançar uma subclasse folha.
- **Exemplo:** Prefira as subclasses folha de `CpfFmt::CpfFormatterTypeError` em vez de lançar `CpfFmt::CpfFormatterTypeError` diretamente.
- **Como capturar:**

```ruby
rescue CpfFmt::CpfFormatterTypeError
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

#### `CpfFmt::CpfFormatterInputTypeError`

- **Herança:** `CpfFmt::CpfFormatterInputTypeError < CpfFmt::CpfFormatterTypeError < BrUtilsCommons::CpfUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — o chamador passou um valor de tipo incorreto.
- **Quando é lançado:** Lançado quando a entrada de CPF não é uma `String` ou um `Array` de strings.
- **Exemplo:**

```ruby
CpfFmt.cpf_fmt(12_345)   # raises CpfFmt::CpfFormatterInputTypeError
```

- **Como capturar:**

```ruby
rescue CpfFmt::CpfFormatterInputTypeError
  # exatamente este modo de falha

rescue CpfFmt::CpfFormatterTypeError
  # ancestral mais amplo que cobre esta família
```

#### `CpfFmt::CpfFormatterInvalidArgumentCombinationException`

- **Herança:** `CpfFmt::CpfFormatterInvalidArgumentCombinationException < BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — o chamador misturou padrões de argumentos mutuamente exclusivos.
- **Quando é lançado:** Lançado quando os pontos de entrada do formatador CpfFmt recebem tanto uma instância/Hash de opções quanto qualquer argumento nomeado não `nil`.
- **Exemplo:**

```ruby
CpfFmt::CpfFormatter.new({ hidden: true }, dash_key: '|')   # raises CpfFmt::CpfFormatterInvalidArgumentCombinationException
```

- **Como capturar:**

```ruby
rescue CpfFmt::CpfFormatterInvalidArgumentCombinationException
  # exatamente este modo de falha

rescue BrUtilsCommons::BrUtilsArgumentError
  # ancestral mais amplo que cobre esta família
```

#### `CpfFmt::CpfFormatterOptionsTypeError`

- **Herança:** `CpfFmt::CpfFormatterOptionsTypeError < CpfFmt::CpfFormatterTypeError < BrUtilsCommons::CpfUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — o chamador passou um valor de tipo incorreto.
- **Quando é lançado:** Lançado quando uma opção de formatação de CPF ou o resultado do callback `on_fail` tem um tipo inválido.
- **Exemplo:**

```ruby
CpfFmt.cpf_fmt('12345678910', hidden: nil)   # raises CpfFmt::CpfFormatterOptionsTypeError
```

- **Como capturar:**

```ruby
rescue CpfFmt::CpfFormatterOptionsTypeError
  # exatamente este modo de falha

rescue CpfFmt::CpfFormatterTypeError
  # ancestral mais amplo que cobre esta família
```

#### `CpfFmt::CpfFormatterInputLengthException`

- **Herança:** `CpfFmt::CpfFormatterInputLengthException < CpfFmt::CpfFormatterException < BrUtilsCommons::CpfUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Erro de domínio — o comprimento de uma string ou coleção viola uma regra de negócio.
- **Quando é construído:** Construído (não lançado) quando a entrada de CPF saneada não contém exatamente 11 caracteres e então passado para `on_fail`.
- **Exemplo:**

```ruby
CpfFmt::CpfFormatter.new.format(
  'short',
  on_fail: ->(_value, error) {
    error   # => #<CpfFmt::CpfFormatterInputLengthException ...> (a CpfFmt::CpfFormatterException)
    'invalid'
  }
)   # => "invalid"
```

- **Como capturar / tratar:**

```ruby
rescue CpfFmt::CpfFormatterInputLengthException
  # exatamente este modo de falha

rescue CpfFmt::CpfFormatterException
  # ancestral mais amplo que cobre esta família
```

#### `CpfFmt::CpfFormatterOptionsForbiddenKeyCharacterException`

- **Herança:** `CpfFmt::CpfFormatterOptionsForbiddenKeyCharacterException < CpfFmt::CpfFormatterException < BrUtilsCommons::CpfUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Erro de domínio — uma opção de chave contém um caractere não permitido na formatação ().
- **Quando é lançado:** Lançado quando uma opção de chave de formatação de CPF contém um caractere não permitido.
- **Exemplo:**

```ruby
CpfFmt.cpf_fmt('12345678910', dot_key: 'å')   # raises CpfFmt::CpfFormatterOptionsForbiddenKeyCharacterException
```

- **Como capturar:**

```ruby
rescue CpfFmt::CpfFormatterOptionsForbiddenKeyCharacterException
  # exatamente este modo de falha

rescue CpfFmt::CpfFormatterException
  # ancestral mais amplo que cobre esta família
```

#### `CpfFmt::CpfFormatterOptionsHiddenRangeInvalidException`

- **Herança:** `CpfFmt::CpfFormatterOptionsHiddenRangeInvalidException < CpfFmt::CpfFormatterException < BrUtilsCommons::CpfUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Erro de domínio — uma opção numérica está fora de uma faixa de domínio aceita.
- **Quando é lançado:** Lançado quando `hidden_start` ou `hidden_end` fica fora da faixa válida de índices `0`–`10` para formatação de CPF.
- **Exemplo:**

```ruby
CpfFmt.cpf_fmt('12345678910', hidden_start: -1)   # raises CpfFmt::CpfFormatterOptionsHiddenRangeInvalidException
```

- **Como capturar:**

```ruby
rescue CpfFmt::CpfFormatterOptionsHiddenRangeInvalidException
  # exatamente este modo de falha

rescue CpfFmt::CpfFormatterException
  # ancestral mais amplo que cobre esta família
```

#### Granularidade de captura

Cada nível é mostrado como um exemplo independente (não os combine em uma única escada de `rescue` — um tratamento nativo amplo tornaria cláusulas mais estreitas inalcançáveis).

```ruby
require 'cpf-fmt'

# 1) Classe nativa — captura erros de uso incorreto desse tipo, inclusive erros de fora da biblioteca.
begin
  CpfFmt.cpf_fmt(12_345)
rescue TypeError
  # `CpfFmt::CpfFormatterInputTypeError`, `CpfFmt::CpfFormatterOptionsTypeError` e qualquer outro TypeError (da biblioteca ou não)
end
```

```ruby
require 'cpf-fmt'

# 1) Classe nativa — captura erros de uso incorreto desse tipo, inclusive erros de fora da biblioteca.
begin
  CpfFmt::CpfFormatter.new({ hidden: true }, dash_key: '|')
rescue ArgumentError
  # `CpfFmt::CpfFormatterInvalidArgumentCombinationException` e qualquer outro ArgumentError (da biblioteca ou não)
end
```

```ruby
require 'cpf-fmt'

# 1) Classe nativa — captura erros de domínio desse tipo, inclusive erros de fora da biblioteca.
begin
  CpfFmt.cpf_fmt('12345678910', dot_key: 'å')
rescue RangeError
  # `CpfFmt::CpfFormatterInputLengthException`, `CpfFmt::CpfFormatterOptionsForbiddenKeyCharacterException`, `CpfFmt::CpfFormatterOptionsHiddenRangeInvalidException` e qualquer outro RangeError (da biblioteca ou não)
end
```

```ruby
require 'cpf-fmt'

# 2) Ancestral de domínio do pacote — captura todas as violações de regra de negócio deste pacote.
begin
  CpfFmt.cpf_fmt('12345678910', dot_key: 'å')
rescue CpfFmt::CpfFormatterException
  # `CpfFmt::CpfFormatterInputLengthException`, `CpfFmt::CpfFormatterOptionsForbiddenKeyCharacterException`, `CpfFmt::CpfFormatterOptionsHiddenRangeInvalidException`, e outras folhas de domínio deste pacote
end
```

```ruby
require 'cpf-fmt'

# 3) BrUtilsCommons::Error — captura tudo que qualquer pacote BR Utils lança, independente da ancestralidade nativa.
begin
  CpfFmt.cpf_fmt(12_345)
rescue BrUtilsCommons::Error
  # todo erro customizado que inclui BrUtilsCommons::Error
end
```

```ruby
require 'cpf-fmt'

# 4) Classe folha específica — captura apenas aquele modo de falha exato.
begin
  CpfFmt.cpf_fmt(12_345)
rescue CpfFmt::CpfFormatterInputTypeError
  # apenas CpfFmt::CpfFormatterInputTypeError
end
```

#### Atributos notáveis

Atributos estruturados em erros lançados ou construídos:

- `CpfFmt::CpfFormatterInputLengthException`: `actual_input`, `evaluated_input`, `expected_length`
- `CpfFmt::CpfFormatterInputTypeError`: `actual_input`, `actual_type`, `expected_type`
- `CpfFmt::CpfFormatterOptionsForbiddenKeyCharacterException`: `option_name`, `actual_input`, `forbidden_characters`
- `CpfFmt::CpfFormatterOptionsHiddenRangeInvalidException`: `option_name`, `actual_input`, `min_expected_value`, `max_expected_value`
- `CpfFmt::CpfFormatterOptionsTypeError`: `option_name`, `actual_input`, `actual_type`, `expected_type`

## API

### Exportações

Após `require 'cpf-fmt'`:

- **`CpfFmt.cpf_fmt`**: `(cpf_input, options = nil, **keywords) -> String` — helper de conveniência.
- **`CpfFmt::CpfFormatter`**: Classe para formatar CPF com opções padrão opcionais; aceita `String` ou `Array<String>` em `format`.
- **`CpfFmt::CpfFormatterOptions`**: Classe que armazena opções; suporta mesclagem via construtor, `set` e argumentos nomeados.
- **`CpfFmt::CPF_LENGTH`**: `11` (constante).
- **`CpfFmt::VERSION`**: string de versão da gem.
- **Predicado de tipo**: `CpfFmt::CpfInput` — `CpfFmt::CpfInput.accept?(value)` / `CpfFmt::CpfInput === value` é verdadeiro apenas para `String` ou `Array<String>`.
- **Erros**: `BrUtilsCommons::Error`, `CpfFmt::CpfFormatterException`, `CpfFmt::CpfFormatterInvalidArgumentCombinationException`, `CpfFmt::CpfFormatterInputTypeError`/`CpfFmt::CpfFormatterOptionsTypeError`, `CpfFmt::CpfFormatterInputLengthException`, `CpfFmt::CpfFormatterOptionsHiddenRangeInvalidException`, `CpfFmt::CpfFormatterOptionsForbiddenKeyCharacterException`.

### Outros recursos disponíveis

- **`CpfFmt::CpfFormatterOptions::CPF_LENGTH`**: `11`.
- **`CpfFmt::CpfFormatterOptions::DISALLOWED_KEY_CHARACTERS`**: Caracteres proibidos em `hidden_key`, `dot_key`, `dash_key`.
- **`CpfFmt::CpfFormatterOptions::DEFAULT_*`**: Valores padrão de cada opção.
- **`CpfFmt::CpfFormatterOptions.default_on_fail`**: Callback padrão compartilhado para falhas.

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
