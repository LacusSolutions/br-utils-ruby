![cpf-utilities para Ruby](https://br-utils.vercel.app/img/cover_cpf-utils.jpg)

> 🌎 [Access documentation in English](./README.md)

Kit em Ruby para formatar, gerar e validar CPF (Cadastro de Pessoa Física). Envolve [`cpf-fmt`](https://rubygems.org/gems/cpf-fmt), [`cpf-gen`](https://rubygems.org/gems/cpf-gen) e [`cpf-val`](https://rubygems.org/gems/cpf-val) em uma única classe fachada (`CpfUtils`).

## Recursos

- ✅ **API unificada**: Helpers de classe `CpfUtils.format` / `.generate` / `.is_valid` (aliases de `CpfUtils::DEFAULT`); `DEFAULT` mutável para ajustes compartilhados
- ✅ **Acesso em dois níveis**: Prefira `CpfUtils::CpfFormatter` / `CpfGenerator` / `CpfValidator` para as classes principais; Options, helpers e erros ficam em `CpfUtils::CpfFmt` / `CpfGen` / `CpfVal` (os irmãos na raiz `CpfFmt` / `CpfGen` / `CpfVal` continuam funcionando)
- ✅ **CPF numérico**: Formatar, gerar e validar CPF de 11 dígitos (`XXX.XXX.XXX-XX`)
- ✅ **Instância reutilizável**: Classe `CpfUtils` com configurações padrão opcionais (opções ou instâncias do formatador/gerador; instância do validador)
- ✅ **Entrada flexível**: `#format` e `#is_valid` aceitam `String` ou `Array` de strings (elementos concatenados na ordem)
- ✅ **Sobrescritas por chamada**: Padrões da instância mais um `Hash`/instância `*Options` por chamada **ou** sobrescritas por palavra-chave em `#format` / `#generate` (não ambos); `#is_valid` recebe apenas a entrada
- ✅ **Tratamento de erros**: Erros dos componentes propagam inalterados; esta gem define `CpfUtils::CpfUtilsTypeMismatchError` e `CpfUtils::CpfUtilsInvalidArgumentCombinationException` para uso indevido da API

## Instalação

Instale a gem diretamente:

```bash
gem install cpf-utilities
```

Ou adicione ao seu `Gemfile` e execute `bundle install`:

```ruby
gem 'cpf-utilities'
```

Isso instala **`cpf-utilities`** junto com [`cpf-fmt`](https://rubygems.org/gems/cpf-fmt), [`cpf-gen`](https://rubygems.org/gems/cpf-gen) e [`cpf-val`](https://rubygems.org/gems/cpf-val). Você **não** precisa de `gem install` / linhas `gem` separados para os pacotes componentes ao usar **`cpf-utilities`**.

## Require

```ruby
require 'cpf-utilities'
```

## Início rápido

Uso básico com helpers de classe (aliases de `CpfUtils::DEFAULT`):

```ruby
require 'cpf-utilities'

cpf = '12345678909'

CpfUtils.format(cpf)                 # => "123.456.789-09"
CpfUtils.format(cpf, hidden: true)   # => "123.***.***-**"
CpfUtils.format(                     # => "123456789_09"
  cpf,
  dot_key: '',
  dash_key: '_'
)

CpfUtils.generate                       # => ex.: "47844241055" (11 dígitos numéricos)
CpfUtils.generate(format: true)         # => ex.: "478.442.410-55"
CpfUtils.generate(prefix: '528250911')  # => ex.: "52825091138"

CpfUtils.is_valid('12345678909')      # => true
CpfUtils.is_valid('123.456.789-09')   # => true
CpfUtils.is_valid('12345678900')      # => false
```

## Utilização

Você pode trabalhar destas formas equivalentes:

1. **`CpfUtils.format` / `.generate` / `.is_valid`** — helpers de classe para chamadas rápidas (encaminham para `DEFAULT`).
2. **`CpfUtils::DEFAULT`** — singleton compartilhado mutável (o mesmo objeto usado pelos helpers de classe; em todo o processo / não isolado por thread).
3. **`CpfUtils.new`** — instância configurável com padrões compartilhados entre formatar, gerar e validar.
4. **Classes principais sob `CpfUtils`** — `CpfUtils::CpfFormatter`, `CpfUtils::CpfGenerator`, `CpfUtils::CpfValidator`.
5. **Módulos aninhados do pacote** — Options, helpers, erros e tipos via `CpfUtils::CpfFmt` / `CpfGen` / `CpfVal` (ex.: `CpfUtils::CpfFmt::CpfFormatterOptions`, `CpfUtils::CpfFmt.cpf_fmt`).
6. **Módulos irmãos na raiz** (ainda suportados) — `CpfFmt`, `CpfGen`, `CpfVal` inalterados.

Todas as abordagens expõem as mesmas opções e comportamento. Para tabelas de opções exaustivas e detalhes específicos de cada componente, consulte o README de cada [pacote incluído](#pacotes-incluídos).

### Opções do formatador

Em `#format(cpf_input, options = nil, **keywords)`, todas as opções são opcionais:

| Opção | Tipo | Padrão | Descrição |
|--------|------|---------|-------------|
| `hidden` | `Boolean` | `false` | Se `true`, mascara dígitos entre `hidden_start` e `hidden_end` com `hidden_key` |
| `hidden_key` | `String` | `'*'` | Caractere(s) usados para substituir os dígitos mascarados |
| `hidden_start` | `Integer` | `3` | Índice inicial (0–10, inclusivo) do intervalo a ocultar |
| `hidden_end` | `Integer` | `10` | Índice final (0–10, inclusivo) do intervalo a ocultar |
| `dot_key` | `String` | `'.'` | Delimitador de ponto (ex.: em `123.456.789`) |
| `dash_key` | `String` | `'-'` | Delimitador de hífen (ex.: antes dos dígitos verificadores `…-09`) |
| `escape` | `Boolean` | `false` | Se `true`, escapa caracteres especiais HTML no resultado |
| `encode` | `Boolean` | `false` | Se `true`, codifica o resultado para URL (similar ao `encodeURIComponent` do JavaScript) |
| `on_fail` | `Proc` / invocável | retorna `''` | Callback quando o tamanho da entrada sanitizada ≠ 11; o retorno é usado como resultado |

### Opções do gerador

Em `#generate(options = nil, **keywords)`, todas as opções são opcionais:

| Opção | Tipo | Padrão | Descrição |
|--------|------|---------|-------------|
| `format` | `Boolean` | `false` | Se `true`, retorna o CPF gerado no formato padrão (`000.000.000-00`) |
| `prefix` | `String` | `''` | String inicial parcial (0–9 dígitos). Não-dígitos são removidos; os caracteres faltantes são gerados e os dígitos verificadores calculados. Prefixos com mais de 9 dígitos são truncados silenciosamente. |

Regras do prefixo: a base (primeiros 9 dígitos) não pode ser todos zeros; 9 dígitos repetidos (ex.: `999999999`) também não são permitidos.

### Helpers de classe (`CpfUtils.format` / `.generate` / `.is_valid`)

Esses métodos de classe são aliases dos mesmos métodos em `CpfUtils::DEFAULT`. Prefira-os para chamadas pontuais:

```ruby
CpfUtils.format('12345678909')
CpfUtils.generate(format: true)
CpfUtils.is_valid('12345678909')
```

### `CpfUtils::DEFAULT` (instância padrão)

`CpfUtils::DEFAULT` é o singleton pré-construído e **mutável** por trás dos helpers de classe (paridade com o export padrão do JS / `cpf_utils` do Python). A configuração é **em todo o processo e compartilhada entre threads**: mutá-lo (ex.: `DEFAULT.formatter = …`) afeta chamadas seguintes a `CpfUtils.format` / `.generate` / `.is_valid` para todos os chamadores no processo. Prefira `CpfUtils.new` ou opções por chamada para trabalho concorrente ou isolado; instâncias personalizadas permanecem independentes de `DEFAULT`:

```ruby
CpfUtils::DEFAULT.formatter = { dash_key: '|' }
CpfUtils.format('12345678909')   # => "123.456.789|09"

custom = CpfUtils.new
custom.format('12345678909')     # => "123.456.789-09" (não afetado)
```

Métodos de instância em `DEFAULT` (e em qualquer instância de `CpfUtils`):

- **`#format(cpf_input, options = nil, **keywords)`**: Formata uma string CPF ou array de strings. Delega ao formatador interno. A entrada deve ter 11 dígitos (após sanitização); caso contrário, `on_fail` é usado.
- **`#generate(options = nil, **keywords)`**: Gera um CPF válido. Delega ao gerador interno.
- **`#is_valid(cpf_input)`**: Retorna `true` se o CPF for válido. Delega ao validador interno. Sem opções por chamada — o validador de CPF não tem nenhuma.

### `CpfUtils` (classe)

Para formatador, gerador ou validador padrão personalizados, crie sua própria instância:

```ruby
require 'cpf-utilities'

utils = CpfUtils.new(
  formatter: { hidden: true, hidden_key: '#' },
  generator: { format: true, prefix: '123' }
)

utils.format('47844241055')        # => "478.###.###-##"
utils.generate                     # => ex.: "123.456.789-09"
utils.is_valid('123.456.789-09')   # => true

# Acessar ou substituir instâncias internas
utils.formatter   # => CpfFmt::CpfFormatter
utils.generator   # => CpfGen::CpfGenerator
utils.validator   # => CpfVal::CpfValidator
```

- **`CpfUtils.new(settings = nil, **keywords)`**: Configurações opcionais. Passe um `Hash` de settings com as chaves `:formatter`, `:generator` e/ou `:validator`, **ou** as mesmas chaves como argumentos nomeados — não ambos (passar ambos lança `CpfUtils::CpfUtilsInvalidArgumentCombinationException`). Para `:formatter` / `:generator`, cada valor pode ser uma instância de componente, uma instância `*Options` (armazenada por referência — mutá-la depois afeta chamadas subsequentes sem sobrescrita por chamada), um `Hash` de opções, ou omitido/`nil` para os padrões. Para `:validator`, passe uma instância de `CpfVal::CpfValidator`, `nil` ou um objeto duck-typed — **não** um `Hash` de opções (não existe `CpfValidatorOptions`).
- **`#format(cpf_input, options = nil, **keywords)`**: Igual à instância padrão; opções por chamada sobrescrevem os padrões do formatador apenas nessa chamada. Passe um `Hash`/`CpfFmt::CpfFormatterOptions` **ou** sobrescritas por palavra-chave — não ambos.
- **`#generate(options = nil, **keywords)`**: Igual à instância padrão; opções por chamada sobrescrevem os padrões do gerador. Passe um `Hash`/`CpfGen::CpfGeneratorOptions` **ou** sobrescritas por palavra-chave — não ambos.
- **`#is_valid(cpf_input)`**: Igual à instância padrão. Sem opções por chamada.
- **`#formatter`**, **`#generator`**, **`#validator`**: Acessores (getters e setters) dos componentes internos. Os setters aceitam as mesmas formas do construtor. Para alterar uma única opção do formatador/gerador sem substituir a instância, mute as opções do componente (ex.: `utils.formatter.options.hidden = true`).

Padrões da instância e sobrescritas por chamada:

```ruby
require 'cpf-utilities'

utils = CpfUtils.new(
  formatter: { hidden: true, hidden_key: '#' },
  generator: { format: true }
)

cpf = '12345678909'

utils.format(cpf)                 # mascarado (padrões do formatador da instância)
utils.format(cpf, hidden: false)  # só nesta chamada: sem máscara
utils.generate(format: false)     # só nesta chamada: saída compacta
utils.is_valid(cpf)               # => true
```

As opções também podem ser passadas como `Hash` (ou instância de opções) em `#format` / `#generate` — sem sobrescritas por palavra-chave:

```ruby
utils.format(cpf, { dash_key: '|' })
utils.generate({ prefix: '12345', format: true })
```

### Usando classes de componente e módulos aninhados

Caminhos preferidos após `require 'cpf-utilities'`:

```ruby
require 'cpf-utilities'

# Classes principais na raiz da fachada
formatter = CpfUtils::CpfFormatter.new(hidden: true)
generator = CpfUtils::CpfGenerator.new(format: true)
validator = CpfUtils::CpfValidator.new

formatter.format('47844241055')   # => "478.***.***-**"

# Options, helpers e erros sob os módulos aninhados do pacote
options = CpfUtils::CpfFmt::CpfFormatterOptions.new(dash_key: '|')
CpfUtils::CpfFmt.cpf_fmt('12345678909')   # => "123.456.789-09"

begin
  CpfUtils::CpfFmt.cpf_fmt(12_345)
rescue CpfUtils::CpfFmt::CpfFormatterInputTypeError
  # tipo de entrada incorreto
end
```

Os irmãos na raiz continuam suportados (os mesmos objetos que os aninhados):

```ruby
CpfFmt.cpf_fmt('12345678909', dash_key: '|')   # => "123.456.789|09"
CpfGen.cpf_gen(format: true)                   # => ex.: "478.442.410-55"
CpfVal.cpf_val('12345678909')                  # => true
CpfFmt::CpfFormatter.new(hidden: true)
```

Consulte [`cpf-fmt`](../cpf-fmt/README.pt.md), [`cpf-gen`](../cpf-gen/README.pt.md) e [`cpf-val`](../cpf-val/README.pt.md) para detalhes completos de opções e erros.

## API

### Exportações

Após `require 'cpf-utilities'`:

- **`CpfUtils`**: Classe fachada para criar uma instância com configurações padrão opcionais de formatador, gerador e validador.
- **`CpfUtils.format` / `.generate` / `.is_valid`**: Helpers de classe que encaminham para `CpfUtils::DEFAULT`.
- **`CpfUtils::DEFAULT`**: Instância pré-construída mutável de `CpfUtils` (o mesmo objeto usado pelos helpers de classe). Em todo o processo / compartilhada entre threads — prefira `CpfUtils.new` ou opções por chamada sob concorrência.
- **`CpfUtils::VERSION`**: String da versão da gem.
- **Atalhos das classes principais**: `CpfUtils::CpfFormatter`, `CpfUtils::CpfGenerator`, `CpfUtils::CpfValidator` (os mesmos objetos das classes irmãs).
- **Módulos aninhados do pacote**: `CpfUtils::CpfFmt`, `CpfUtils::CpfGen`, `CpfUtils::CpfVal` — superfície completa do irmão (Options, helpers, erros, tipos). Options/helpers/erros **não** são aliasados na raiz de `CpfUtils`.
- **Módulos irmãos na raiz** (ainda suportados): `CpfFmt`, `CpfGen`, `CpfVal` — os mesmos objetos que os aninhados.

### Erros e exceções

`CpfUtils` define apenas erros de uso incorreto da API para as regras de argumentos desta gem. Erros de componentes são lançados pelos pacotes incluídos e propagam sem alteração; todo erro customizado inclui o módulo marcador compartilhado `BrUtilsCommons::Error`.

Os erros compartilham a hierarquia comum dos pacotes BR Utils: erros de tipo descendem de `BrUtilsCommons::BrUtilsTypeError` (`TypeError`), erros de combinação de argumentos descendem de `BrUtilsCommons::BrUtilsArgumentError` (`ArgumentError`) e erros de domínio descendem de `BrUtilsCommons::BrUtilsException` (`RangeError`). `rescue BrUtilsCommons::Error` captura todo erro customizado de todos os pacotes BR Utils.

Esta gem **não** define erros de domínio próprios — falhas de domínio vêm apenas dos [pacotes incluídos](#propagado-dos-pacotes-incluídos) e mantêm os namespaces desses pacotes. Falhas de comprimento na formatação são entregues a `on_fail` (não lançadas); dados inválidos em `#is_valid` retornam `false`.

Os erros definidos por esta gem são apenas de **uso incorreto da API** (tipo errado ou combinação inválida de argumentos). Eles vivem em `BrUtilsCommons` e são reexportados sob o namespace `CpfUtils` como os mesmos objetos de classe, junto com os aliases de raiz/base `CpfUtils::CpfUtilsException` e `CpfUtils::CpfUtilsTypeError`. A folha de tipo incorreto de settings preserva a mensagem legada `"CpfUtils settings must be a Hash. Got <Class>."`. Esta gem **não** define folhas de domínio próprias.

##### Resumo

| Class | Herda de | Categoria | Condição de disparo |
|---|---|---|---|
| `CpfUtils::CpfUtilsInvalidArgumentCombinationException` | `BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (+ `include BrUtilsCommons::Error`) | Uso incorreto da API | Lançado quando `CpfUtils.new`, `#format`, `#generate` ou os helpers de classe recebem tanto um Hash/instância de settings/options não `nil` quanto qualquer argumento nomeado não `nil`. |
| `CpfUtils::CpfUtilsTypeMismatchError` | `CpfUtils::CpfUtilsTypeError < TypeError` (+ `include BrUtilsCommons::Error`) | Uso incorreto da API | Lançado quando `CpfUtils.new` recebe um argumento `settings` não `nil` que não é um `Hash`. |

##### `BrUtilsCommons::Error` (módulo marcador)

- **Herança:** módulo marcador incluído em todo erro da biblioteca via `include` (não é uma classe).
- **Categoria:** N/A (apenas alvo de captura) — não é um modo de falha por si só.
- **Quando é lançado:** Nunca lançado diretamente; incluído em todo erro customizado que a biblioteca lança ou constrói para `on_fail`.
- **Exemplo:** N/A
- **Como capturar:**

```ruby
rescue BrUtilsCommons::Error
  # todo erro customizado de qualquer pacote BR Utils
```

##### `CpfUtils::CpfUtilsException`

- **Herança:** `CpfUtils::CpfUtilsException < BrUtilsCommons::CpfUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Erro de domínio — alias de namespace para a raiz de domínio compartilhada de CPF; esta gem não define folhas de domínio próprias.
- **Quando é lançado:** Não é lançado diretamente por esta gem; falhas de domínio dos pacotes CPF incluídos descendem deste alias.
- **Exemplo:** Prefira uma folha de componente incluída, como `CpfFmt::CpfFormatterOptionsHiddenRangeInvalidException`.
- **Como capturar:**

```ruby
rescue CpfUtils::CpfUtilsException
  # toda falha de domínio dos pacotes CPF incluídos
```

##### `CpfUtils::CpfUtilsTypeError`

- **Herança:** `CpfUtils::CpfUtilsTypeError < BrUtilsCommons::CpfUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — ancestral para violações de contrato de tipo.
- **Quando é lançado:** Não é lançado diretamente; prefira lançar uma subclasse folha.
- **Exemplo:** Prefira as subclasses folha de `CpfUtils::CpfUtilsTypeError` em vez de lançar `CpfUtils::CpfUtilsTypeError` diretamente.
- **Como capturar:**

```ruby
rescue CpfUtils::CpfUtilsTypeError
  # toda violação de contrato de tipo deste pacote
```

##### `BrUtilsCommons::BrUtilsArgumentError`

- **Herança:** `BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — ancestral compartilhado de todo erro de combinação inválida de argumentos entre pacotes BR Utils.
- **Quando é lançado:** Não é lançado diretamente; prefira lançar uma folha concreta `*InvalidArgumentCombinationException`.
- **Exemplo:** Prefira uma folha concreta em vez de lançar `BrUtilsCommons::BrUtilsArgumentError` diretamente.
- **Como capturar:**

```ruby
rescue BrUtilsCommons::BrUtilsArgumentError
  # todo erro de combinação inválida de argumentos entre pacotes BR Utils
```

##### `CpfUtils::CpfUtilsInvalidArgumentCombinationException`

- **Herança:** `CpfUtils::CpfUtilsInvalidArgumentCombinationException < BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — o chamador misturou padrões de argumentos mutuamente exclusivos.
- **Quando é lançado:** Lançado quando `CpfUtils.new`, `#format`, `#generate` ou os helpers de classe recebem tanto um Hash/instância de settings/options não `nil` quanto qualquer argumento nomeado não `nil`.
- **Exemplo:**

```ruby
CpfUtils.new({ formatter: {} }, generator: CpfGen::CpfGenerator.new)
# raises CpfUtils::CpfUtilsInvalidArgumentCombinationException
```

- **Como capturar:**

```ruby
rescue CpfUtils::CpfUtilsInvalidArgumentCombinationException
  # exatamente este modo de falha

rescue BrUtilsCommons::BrUtilsArgumentError
  # ancestral mais amplo que cobre esta família
```

##### `CpfUtils::CpfUtilsTypeMismatchError`

- **Herança:** `CpfUtils::CpfUtilsTypeMismatchError < CpfUtils::CpfUtilsTypeError < BrUtilsCommons::CpfUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — o chamador passou um valor de tipo incorreto.
- **Quando é lançado:** Lançado quando `CpfUtils.new` recebe um argumento `settings` não `nil` que não é um `Hash`.
- **Exemplo:**

```ruby
CpfUtils.new('not-a-hash')   # raises CpfUtils::CpfUtilsTypeMismatchError
CpfUtils.new(false)          # raises CpfUtils::CpfUtilsTypeMismatchError
```

- **Como capturar:**

```ruby
rescue CpfUtils::CpfUtilsTypeMismatchError
  # exatamente este modo de falha

rescue CpfUtils::CpfUtilsTypeError
  # ancestral mais amplo que cobre esta família
```

##### Granularidade de captura

Cada nível é mostrado como um exemplo independente (não os combine em uma única escada de `rescue` — um tratamento nativo amplo tornaria cláusulas mais estreitas inalcançáveis).

```ruby
require 'cpf-utilities'

# 1) Classe nativa — captura erros de uso incorreto desse tipo, inclusive erros de fora da biblioteca.
begin
  CpfUtils.new('not-a-hash')
rescue TypeError
  # `CpfUtils::CpfUtilsTypeMismatchError` e qualquer outro TypeError (da biblioteca ou não)
end
```

```ruby
require 'cpf-utilities'

# 1) Classe nativa — captura erros de uso incorreto desse tipo, inclusive erros de fora da biblioteca.
begin
  CpfUtils.new({ formatter: {} }, generator: CpfGen::CpfGenerator.new)
rescue ArgumentError
  # `CpfUtils::CpfUtilsInvalidArgumentCombinationException` e qualquer outro ArgumentError (da biblioteca ou não)
end
```

```ruby
require 'cpf-utilities'

# 2) Ancestral de domínio do pacote — este pacote não define folhas de domínio.
# Falhas de domínio de outros pacotes BR Utils são capturadas por
# BrUtilsCommons::BrUtilsException.
begin
  CpfUtils.new({ formatter: {} }, generator: CpfGen::CpfGenerator.new)
rescue BrUtilsCommons::BrUtilsException
  # falhas de domínio de outros pacotes BR Utils (não lançadas por este pacote)
end
```

```ruby
require 'cpf-utilities'

# 3) BrUtilsCommons::Error — captura tudo que qualquer pacote BR Utils lança, independente da ancestralidade nativa.
begin
  CpfUtils.new({ formatter: {} }, generator: CpfGen::CpfGenerator.new)
rescue BrUtilsCommons::Error
  # todo erro customizado que inclui BrUtilsCommons::Error
end
```

```ruby
require 'cpf-utilities'

# 4) Classe folha específica — captura apenas aquele modo de falha exato.
begin
  CpfUtils.new({ formatter: {} }, generator: CpfGen::CpfGenerator.new)
rescue CpfUtils::CpfUtilsInvalidArgumentCombinationException
  # apenas CpfUtils::CpfUtilsInvalidArgumentCombinationException
end
```

##### Atributos notáveis

Atributos estruturados em erros lançados ou construídos:

- `CpfUtils::CpfUtilsTypeMismatchError`: `actual_input`, `actual_type`, `expected_type`

##### Propagado dos pacotes incluídos

Os erros de componentes mantêm seus namespaces de pacote e propagam sem alteração pela fachada (e via APIs aninhadas / irmãs na raiz). Todo erro customizado inclui `BrUtilsCommons::Error` para captura ampla. Dados CPF/CNPJ inválidos em `#is_valid` retornam `false` (sem exceção de domínio). Falhas de comprimento na formatação **não** são lançadas por `#format` — são entregues a **`on_fail`** como a exceção de comprimento de entrada do pacote (o `on_fail` padrão retorna `''`).

A tabela abaixo lista as classes propagadas; consulte o README de cada pacote incluído para entradas completas em cinco partes e exemplos.

| Class | Herda de | Categoria | Condição de disparo |
|---|---|---|---|
| `CpfFmt::CpfFormatterInputTypeError` | `CpfFmt::CpfFormatterTypeError < TypeError` | Uso incorreto da API | Lançado quando a entrada de CPF não é uma `String` ou um `Array` de strings. |
| `CpfFmt::CpfFormatterInvalidArgumentCombinationException` | `BrUtilsCommons::BrUtilsArgumentError < ArgumentError` | Uso incorreto da API | Lançado quando os pontos de entrada do formatador CpfFmt recebem tanto uma instância/Hash de opções quanto qualquer argumento nomeado não `nil`. |
| `CpfFmt::CpfFormatterOptionsTypeError` | `CpfFmt::CpfFormatterTypeError < TypeError` | Uso incorreto da API | Lançado quando uma opção de formatação de CPF ou o resultado do callback `on_fail` tem um tipo inválido. |
| `CpfFmt::CpfFormatterInputLengthException` | `CpfFmt::CpfFormatterException < RangeError` | Erro de domínio | Construído (não lançado) quando a entrada de CPF saneada não contém exatamente 11 caracteres e então passado para `on_fail`. |
| `CpfFmt::CpfFormatterOptionsForbiddenKeyCharacterException` | `CpfFmt::CpfFormatterException < RangeError` | Erro de domínio | Lançado quando uma opção de chave de formatação de CPF contém um caractere não permitido. |
| `CpfFmt::CpfFormatterOptionsHiddenRangeInvalidException` | `CpfFmt::CpfFormatterException < RangeError` | Erro de domínio | Lançado quando `hidden_start` ou `hidden_end` fica fora da faixa válida de índices `0`–`10` para formatação de CPF. |
| `CpfGen::CpfGeneratorInvalidArgumentCombinationException` | `BrUtilsCommons::BrUtilsArgumentError < ArgumentError` | Uso incorreto da API | Lançado quando os pontos de entrada do gerador recebem tanto uma instância/Hash de opções quanto qualquer argumento nomeado não `nil`. |
| `CpfGen::CpfGeneratorOptionsTypeError` | `CpfGen::CpfGeneratorTypeError < TypeError` | Uso incorreto da API | Lançado quando uma opção do gerador de CPF tem um tipo inválido. |
| `CpfGen::CpfGeneratorOptionPrefixInvalidException` | `CpfGen::CpfGeneratorException < RangeError` | Erro de domínio | Lançado quando `prefix` é inelegível (base ID zerado ou 9 dígitos repetidos). |
| `CpfVal::CpfValidatorInputTypeError` | `CpfVal::CpfValidatorTypeError < TypeError` | Uso incorreto da API | Lançado quando a entrada CPF não é uma `String` ou um `Array` de strings. |

Referências dos pacotes incluídos: [`cpf-fmt`](../cpf-fmt/README.pt.md), [`cpf-gen`](../cpf-gen/README.pt.md), [`cpf-val`](../cpf-val/README.pt.md).

### Pacotes incluídos

| Pacote | Principais recursos | README |
|--------|---------------------|--------|
| [`cpf-fmt`](https://rubygems.org/gems/cpf-fmt) | `CpfFmt::CpfFormatter`, `CpfFmt::CpfFormatterOptions`, `CpfFmt.cpf_fmt` | [docs](../cpf-fmt/README.pt.md) |
| [`cpf-gen`](https://rubygems.org/gems/cpf-gen) | `CpfGen::CpfGenerator`, `CpfGen::CpfGeneratorOptions`, `CpfGen.cpf_gen` | [docs](../cpf-gen/README.pt.md) |
| [`cpf-val`](https://rubygems.org/gems/cpf-val) | `CpfVal::CpfValidator`, `CpfVal.cpf_val` | [docs](../cpf-val/README.pt.md) |

Todos os pacotes acima são instalados como dependências de **`cpf-utilities`**. Para tabelas de opções exaustivas, listas de exceções e comportamento em casos extremos, consulte o README de cada pacote.

## Contribuição e suporte

Contribuições são bem-vindas! Consulte as [Diretrizes de contribuição](https://github.com/LacusSolutions/br-utils-ruby/blob/main/CONTRIBUTING.md). Se o projeto for útil para você, considere:

- ⭐ Dar uma estrela no repositório
- 🤝 Contribuir com código
- 💡 [Sugerir novas funcionalidades](https://github.com/LacusSolutions/br-utils-ruby/issues)
- 🐛 [Reportar bugs](https://github.com/LacusSolutions/br-utils-ruby/issues)

## Licença

Este projeto está sob a licença MIT — veja o arquivo [LICENSE](https://github.com/LacusSolutions/br-utils-ruby/blob/main/LICENSE).

## Changelog

Veja o [CHANGELOG](./CHANGELOG.md) para alterações e histórico de versões.

---

Feito com ❤️ por [Lacus Solutions](https://github.com/LacusSolutions)
