![cnpj-utilities para Ruby](https://br-utils.vercel.app/img/cover_cnpj-utils.jpg)

> 🚀 **Suporte total ao [novo formato alfanumérico de CNPJ](https://github.com/user-attachments/files/23937961/calculodvcnpjalfanaumerico.pdf).**

> 🌎 [Access documentation in English](./README.md)

Kit em Ruby para formatar, gerar e validar CNPJ (Cadastro Nacional da Pessoa Jurídica). Envolve [`cnpj-fmt`](https://rubygems.org/gems/cnpj-fmt), [`cnpj-gen`](https://rubygems.org/gems/cnpj-gen) e [`cnpj-val`](https://rubygems.org/gems/cnpj-val) em uma única classe fachada (`CnpjUtils`).

## Recursos

- ✅ **API unificada**: Helpers de classe `CnpjUtils.format` / `.generate` / `.is_valid` (aliases de `CnpjUtils::DEFAULT`); `DEFAULT` mutável para ajustes compartilhados
- ✅ **Acesso em dois níveis**: Prefira `CnpjUtils::CnpjFormatter` / `CnpjGenerator` / `CnpjValidator` para as classes principais; Options, helpers e erros ficam em `CnpjUtils::CnpjFmt` / `CnpjGen` / `CnpjVal` (os irmãos na raiz `CnpjFmt` / `CnpjGen` / `CnpjVal` continuam funcionando)
- ✅ **CNPJ alfanumérico**: Formatar, gerar e validar CNPJ de 14 caracteres numérico ou alfanumérico
- ✅ **Instância reutilizável**: Classe `CnpjUtils` com configurações padrão opcionais (opções ou instâncias do formatador, gerador e validador)
- ✅ **Entrada flexível**: `#format` e `#is_valid` aceitam `String` ou `Array` de strings (elementos concatenados na ordem)
- ✅ **Sobrescritas por chamada**: Padrões da instância mais um `Hash`/instância `*Options` por chamada **ou** sobrescritas por palavra-chave (não ambos)
- ✅ **Tratamento de erros**: Erros dos componentes propagam inalterados; esta gem define `CnpjUtils::CnpjUtilsTypeMismatchError` e `CnpjUtils::CnpjUtilsInvalidArgumentCombinationException` para uso indevido da API

## Instalação

Instale a gem diretamente:

```bash
gem install cnpj-utilities
```

Ou adicione ao seu `Gemfile` e execute `bundle install`:

```ruby
gem 'cnpj-utilities'
```

Isso instala **`cnpj-utilities`** junto com [`cnpj-fmt`](https://rubygems.org/gems/cnpj-fmt), [`cnpj-gen`](https://rubygems.org/gems/cnpj-gen) e [`cnpj-val`](https://rubygems.org/gems/cnpj-val). Você **não** precisa de `gem install` / linhas `gem` separados para os pacotes componentes ao usar **`cnpj-utilities`**.

## Require

```ruby
require 'cnpj-utilities'
```

## Início rápido

Uso básico com helpers de classe (aliases de `CnpjUtils::DEFAULT`):

```ruby
require 'cnpj-utilities'

cnpj = '03603568000195'

CnpjUtils.format(cnpj)                 # => "03.603.568/0001-95"
CnpjUtils.format(cnpj, hidden: true)   # => "03.603.***/****-**"
CnpjUtils.format(                      # => "03603568|0001_95"
  cnpj,
  dot_key: '',
  slash_key: '|',
  dash_key: '_'
)

CnpjUtils.generate                    # => ex.: "AB123CDE000155" (14 caracteres alfanuméricos)
CnpjUtils.generate(format: true)         # => ex.: "AB.123.CDE/0001-55"
CnpjUtils.generate(prefix: '45623767')   # => ex.: "45623767000296"
CnpjUtils.generate(type: 'numeric')      # => ex.: "65453043000178" (apenas dígitos)

CnpjUtils.is_valid('98765432000198')       # => true
CnpjUtils.is_valid('98.765.432/0001-98')   # => true
CnpjUtils.is_valid('1QB5UKALPYFP59')       # => true (alfanumérico)
CnpjUtils.is_valid('98765432000199')       # => false
```

## Utilização

Você pode trabalhar destas formas equivalentes:

1. **`CnpjUtils.format` / `.generate` / `.is_valid`** — helpers de classe para chamadas rápidas (encaminham para `DEFAULT`).
2. **`CnpjUtils::DEFAULT`** — singleton compartilhado mutável (o mesmo objeto usado pelos helpers de classe; em todo o processo / não isolado por thread).
3. **`CnpjUtils.new`** — instância configurável com padrões compartilhados entre formatar, gerar e validar.
4. **Classes principais sob `CnpjUtils`** — `CnpjUtils::CnpjFormatter`, `CnpjUtils::CnpjGenerator`, `CnpjUtils::CnpjValidator`.
5. **Módulos aninhados do pacote** — Options, helpers, erros e tipos via `CnpjUtils::CnpjFmt` / `CnpjGen` / `CnpjVal` (ex.: `CnpjUtils::CnpjFmt::CnpjFormatterOptions`, `CnpjUtils::CnpjFmt.cnpj_fmt`).
6. **Módulos irmãos na raiz** (ainda suportados) — `CnpjFmt`, `CnpjGen`, `CnpjVal` inalterados.

Todas as abordagens expõem as mesmas opções e comportamento. Para tabelas de opções exaustivas e detalhes específicos de cada componente, consulte o README de cada [pacote incluído](#pacotes-incluídos).

### Opções do formatador

Em `#format(cnpj_input, options = nil, **keywords)`, todas as opções são opcionais:

| Opção | Tipo | Padrão | Descrição |
|--------|------|---------|-------------|
| `hidden` | `Boolean` | `false` | Se `true`, mascara caracteres entre `hidden_start` e `hidden_end` com `hidden_key` |
| `hidden_key` | `String` | `'*'` | Caractere(s) usados para substituir os caracteres mascarados |
| `hidden_start` | `Integer` | `5` | Índice inicial (0–13, inclusivo) do intervalo a ocultar |
| `hidden_end` | `Integer` | `13` | Índice final (0–13, inclusivo) do intervalo a ocultar |
| `dot_key` | `String` | `'.'` | Delimitador de ponto (ex.: em `12.345.678`) |
| `slash_key` | `String` | `'/'` | Delimitador de barra (ex.: antes da filial `…/0001-90`) |
| `dash_key` | `String` | `'-'` | Delimitador de hífen (ex.: antes dos dígitos verificadores `…-90`) |
| `escape` | `Boolean` | `false` | Se `true`, escapa caracteres especiais HTML no resultado |
| `encode` | `Boolean` | `false` | Se `true`, codifica o resultado para URL (similar ao `encodeURIComponent` do JavaScript) |
| `on_fail` | `Proc` / invocável | retorna `''` | Callback quando o tamanho da entrada sanitizada ≠ 14; o retorno é usado como resultado |

### Opções do gerador

Em `#generate(options = nil, **keywords)`, todas as opções são opcionais:

| Opção | Tipo | Padrão | Descrição |
|--------|------|---------|-------------|
| `format` | `Boolean` | `false` | Se `true`, retorna o CNPJ gerado no formato padrão (`00.000.000/0000-00`) |
| `prefix` | `String` | `''` | String inicial parcial (0–12 caracteres alfanuméricos). Os caracteres faltantes são gerados e os dígitos verificadores calculados. |
| `type` | `String` | `'alphanumeric'` | Conjunto de caracteres da parte gerada aleatoriamente: `'numeric'`, `'alphabetic'` ou `'alphanumeric'`. **Os dígitos verificadores são sempre numéricos.** |

Regras do prefixo: a base (primeiros 8 caracteres) e a filial (caracteres 9–12) não podem ser todos zeros; 12 dígitos repetidos (ex.: `111111111111`) também não são permitidos.

### Opções do validador

Em `#is_valid(cnpj_input, options = nil, **keywords)`, todas as opções são opcionais:

| Opção | Tipo | Padrão | Descrição |
|--------|------|---------|-------------|
| `case_sensitive` | `Boolean` | `true` | Se `false`, letras minúsculas são aceitas para CNPJ alfanumérico (a entrada é convertida para maiúsculas antes da validação). |
| `type` | `String` | `'alphanumeric'` | `'numeric'`: apenas dígitos (0–9); `'alphanumeric'`: dígitos e letras (0–9, A–Z). |

### Helpers de classe (`CnpjUtils.format` / `.generate` / `.is_valid`)

Esses métodos de classe são aliases dos mesmos métodos em `CnpjUtils::DEFAULT`. Prefira-os para chamadas pontuais:

```ruby
CnpjUtils.format('03603568000195')
CnpjUtils.generate(type: 'numeric')
CnpjUtils.is_valid('98765432000198')
```

### `CnpjUtils::DEFAULT` (instância padrão)

`CnpjUtils::DEFAULT` é o singleton pré-construído e **mutável** por trás dos helpers de classe (paridade com o export padrão do JS / `cnpj_utils` do Python). A configuração é **em todo o processo e compartilhada entre threads**: mutá-lo (ex.: `DEFAULT.formatter = …`) afeta chamadas seguintes a `CnpjUtils.format` / `.generate` / `.is_valid` para todos os chamadores no processo. Prefira `CnpjUtils.new` ou opções por chamada para trabalho concorrente ou isolado; instâncias personalizadas permanecem independentes de `DEFAULT`:

```ruby
CnpjUtils::DEFAULT.formatter = { slash_key: '|' }
CnpjUtils.format('01ABC234000X56')   # => "01.ABC.234|000X-56"

custom = CnpjUtils.new
custom.format('01ABC234000X56')      # => "01.ABC.234/000X-56" (não afetado)
```

Métodos de instância em `DEFAULT` (e em qualquer instância de `CnpjUtils`):

- **`#format(cnpj_input, options = nil, **keywords)`**: Formata uma string CNPJ ou array de strings. Delega ao formatador interno. A entrada deve ter 14 caracteres alfanuméricos (após sanitização); caso contrário, `on_fail` é usado.
- **`#generate(options = nil, **keywords)`**: Gera um CNPJ válido. Delega ao gerador interno.
- **`#is_valid(cnpj_input, options = nil, **keywords)`**: Retorna `true` se o CNPJ for válido. Delega ao validador interno.

### `CnpjUtils` (classe)

Para formatador, gerador ou validador padrão personalizados, crie sua própria instância:

```ruby
require 'cnpj-utilities'

utils = CnpjUtils.new(
  formatter: { hidden: true, hidden_key: '#' },
  generator: { type: 'numeric', format: true },
  validator: { type: 'numeric', case_sensitive: false }
)

utils.format('RK0CMT3W000100')         # => "RK.0CM.###/####-##"
utils.generate                         # => ex.: "73.008.535/0005-06"
utils.is_valid('98.765.432/0001-98')   # => true

# Acessar ou substituir instâncias internas
utils.formatter   # => CnpjFmt::CnpjFormatter
utils.generator   # => CnpjGen::CnpjGenerator
utils.validator   # => CnpjVal::CnpjValidator
```

- **`CnpjUtils.new(settings = nil, **keywords)`**: Configurações opcionais. Passe um `Hash` de settings com as chaves `:formatter`, `:generator` e/ou `:validator`, **ou** as mesmas chaves como argumentos nomeados — não ambos (passar ambos lança `CnpjUtils::CnpjUtilsInvalidArgumentCombinationException`). Cada valor pode ser uma instância de componente, uma instância `*Options` (armazenada por referência — mutá-la depois afeta chamadas subsequentes sem sobrescrita por chamada), um `Hash` de opções, ou omitido/`nil` para os padrões.
- **`#format(cnpj_input, options = nil, **keywords)`**: Igual à instância padrão; opções por chamada sobrescrevem os padrões do formatador apenas nessa chamada. Passe um `Hash`/`CnpjFmt::CnpjFormatterOptions` **ou** sobrescritas por palavra-chave — não ambos.
- **`#generate(options = nil, **keywords)`**: Igual à instância padrão; opções por chamada sobrescrevem os padrões do gerador. Passe um `Hash`/`CnpjGen::CnpjGeneratorOptions` **ou** sobrescritas por palavra-chave — não ambos.
- **`#is_valid(cnpj_input, options = nil, **keywords)`**: Igual à instância padrão; opções por chamada sobrescrevem os padrões do validador. Passe um `Hash`/`CnpjVal::CnpjValidatorOptions` **ou** sobrescritas por palavra-chave — não ambos.
- **`#formatter`**, **`#generator`**, **`#validator`**: Acessores (getters e setters) dos componentes internos. Os setters aceitam as mesmas formas do construtor. Para alterar uma única opção sem substituir a instância, mute as opções do componente (ex.: `utils.formatter.options.hidden = true`).

Padrões da instância e sobrescritas por chamada:

```ruby
require 'cnpj-utilities'

utils = CnpjUtils.new(
  formatter: { hidden: true, hidden_key: '#' },
  generator: { format: true },
  validator: { type: 'numeric' }
)

cnpj = '03603568000195'

utils.format(cnpj)                 # mascarado (padrões do formatador da instância)
utils.format(cnpj, hidden: false)  # só nesta chamada: sem máscara
utils.generate(format: false)      # só nesta chamada: saída compacta
utils.is_valid('1QB5UKALPYFP59')   # => false (validador da instância é só numérico)
utils.is_valid(                    # => true nesta chamada
  '1QB5UKALPYFP59',
  type: 'alphanumeric'
)
```

As opções também podem ser passadas como `Hash` (ou instância de opções) em cada método — sem sobrescritas por palavra-chave:

```ruby
utils.format(cnpj, { slash_key: '|' })
utils.generate({ prefix: '12345', type: 'numeric' })
utils.is_valid('1QB5UKALPYFP59', { case_sensitive: false })
```

### Usando classes de componente e módulos aninhados

Caminhos preferidos após `require 'cnpj-utilities'`:

```ruby
require 'cnpj-utilities'

# Classes principais na raiz da fachada
formatter = CnpjUtils::CnpjFormatter.new(hidden: true)
generator = CnpjUtils::CnpjGenerator.new(type: 'numeric')
validator = CnpjUtils::CnpjValidator.new

formatter.format('AB123XYZ000123')   # => "AB.123.***/****-**"

# Options, helpers e erros sob os módulos aninhados do pacote
options = CnpjUtils::CnpjFmt::CnpjFormatterOptions.new(slash_key: '|')
CnpjUtils::CnpjFmt.cnpj_fmt('03603568000195')   # => "03.603.568/0001-95"

begin
  CnpjUtils::CnpjFmt.cnpj_fmt(12_345)
rescue CnpjUtils::CnpjFmt::CnpjFormatterInputTypeError
  # tipo de entrada incorreto
end
```

Os irmãos na raiz continuam suportados (os mesmos objetos que os aninhados):

```ruby
CnpjFmt.cnpj_fmt('01ABC234000X56', slash_key: '|')   # => "01.ABC.234|000X-56"
CnpjGen.cnpj_gen(type: 'numeric')                    # => ex.: "65453043000178"
CnpjVal.cnpj_val('9JN7MGLJZXIO50')                   # => true
CnpjFmt::CnpjFormatter.new(hidden: true)
```

Consulte [`cnpj-fmt`](../cnpj-fmt/README.pt.md), [`cnpj-gen`](../cnpj-gen/README.pt.md) e [`cnpj-val`](../cnpj-val/README.pt.md) para detalhes completos de opções e erros.

## API

### Exportações

Após `require 'cnpj-utilities'`:

- **`CnpjUtils`**: Classe fachada para criar uma instância com configurações padrão opcionais de formatador, gerador e validador.
- **`CnpjUtils.format` / `.generate` / `.is_valid`**: Helpers de classe que encaminham para `CnpjUtils::DEFAULT`.
- **`CnpjUtils::DEFAULT`**: Instância pré-construída mutável de `CnpjUtils` (o mesmo objeto usado pelos helpers de classe). Em todo o processo / compartilhada entre threads — prefira `CnpjUtils.new` ou opções por chamada sob concorrência.
- **`CnpjUtils::VERSION`**: String da versão da gem.
- **Atalhos das classes principais**: `CnpjUtils::CnpjFormatter`, `CnpjUtils::CnpjGenerator`, `CnpjUtils::CnpjValidator` (os mesmos objetos das classes irmãs).
- **Módulos aninhados do pacote**: `CnpjUtils::CnpjFmt`, `CnpjUtils::CnpjGen`, `CnpjUtils::CnpjVal` — superfície completa do irmão (Options, helpers, erros, tipos). Options/helpers/erros **não** são aliasados na raiz de `CnpjUtils`.
- **Módulos irmãos na raiz** (ainda suportados): `CnpjFmt`, `CnpjGen`, `CnpjVal` — os mesmos objetos que os aninhados.

### Erros e exceções

`CnpjUtils` define apenas erros de uso incorreto da API para as regras de argumentos desta gem. Erros de componentes são lançados pelos pacotes incluídos e propagam sem alteração; todo erro customizado inclui o módulo marcador compartilhado `BrUtilsCommons::Error`.

Os erros compartilham a hierarquia comum dos pacotes BR Utils: erros de tipo descendem de `BrUtilsCommons::BrUtilsTypeError` (`TypeError`), erros de combinação de argumentos descendem de `BrUtilsCommons::BrUtilsArgumentError` (`ArgumentError`) e erros de domínio descendem de `BrUtilsCommons::BrUtilsException` (`RangeError`). `rescue BrUtilsCommons::Error` captura todo erro customizado de todos os pacotes BR Utils.

Esta gem **não** define erros de domínio próprios — falhas de domínio vêm apenas dos [pacotes incluídos](#propagado-dos-pacotes-incluídos) e mantêm os namespaces desses pacotes. Falhas de comprimento na formatação são entregues a `on_fail` (não lançadas); dados inválidos em `#is_valid` retornam `false`.

Os erros definidos por esta gem são apenas de **uso incorreto da API** (tipo errado ou combinação inválida de argumentos). Eles vivem em `BrUtilsCommons` e são reexportados sob o namespace `CnpjUtils` como os mesmos objetos de classe, junto com os aliases de raiz/base `CnpjUtils::CnpjUtilsException` e `CnpjUtils::CnpjUtilsTypeError`. A folha de tipo incorreto de settings preserva a mensagem legada `"CnpjUtils settings must be a Hash. Got <Class>."`. Esta gem **não** define folhas de domínio próprias.

##### Resumo

| Class | Herda de | Categoria | Condição de disparo |
|---|---|---|---|
| `CnpjUtils::CnpjUtilsInvalidArgumentCombinationException` | `BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (+ `include BrUtilsCommons::Error`) | Uso incorreto da API | Lançado quando `CnpjUtils.new`, `#format`, `#generate`, `#is_valid` ou os helpers de classe recebem tanto um Hash/instância de settings/options não `nil` quanto qualquer argumento nomeado não `nil`. |
| `CnpjUtils::CnpjUtilsTypeMismatchError` | `CnpjUtils::CnpjUtilsTypeError < TypeError` (+ `include BrUtilsCommons::Error`) | Uso incorreto da API | Lançado quando `CnpjUtils.new` recebe um argumento `settings` não `nil` que não é um `Hash`. |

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

##### `CnpjUtils::CnpjUtilsException`

- **Herança:** `CnpjUtils::CnpjUtilsException < BrUtilsCommons::CnpjUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Erro de domínio — alias de namespace para a raiz de domínio compartilhada de CNPJ; esta gem não define folhas de domínio próprias.
- **Quando é lançado:** Não é lançado diretamente por esta gem; falhas de domínio dos pacotes CNPJ incluídos descendem deste alias.
- **Exemplo:** Prefira uma folha de componente incluída, como `CnpjFmt::CnpjFormatterOptionsHiddenRangeInvalidException`.
- **Como capturar:**

```ruby
rescue CnpjUtils::CnpjUtilsException
  # toda falha de domínio dos pacotes CNPJ incluídos
```

##### `CnpjUtils::CnpjUtilsTypeError`

- **Herança:** `CnpjUtils::CnpjUtilsTypeError < BrUtilsCommons::CnpjUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — ancestral para violações de contrato de tipo.
- **Quando é lançado:** Não é lançado diretamente; prefira lançar uma subclasse folha.
- **Exemplo:** Prefira as subclasses folha de `CnpjUtils::CnpjUtilsTypeError` em vez de lançar `CnpjUtils::CnpjUtilsTypeError` diretamente.
- **Como capturar:**

```ruby
rescue CnpjUtils::CnpjUtilsTypeError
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

##### `CnpjUtils::CnpjUtilsInvalidArgumentCombinationException`

- **Herança:** `CnpjUtils::CnpjUtilsInvalidArgumentCombinationException < BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — o chamador misturou padrões de argumentos mutuamente exclusivos.
- **Quando é lançado:** Lançado quando `CnpjUtils.new`, `#format`, `#generate`, `#is_valid` ou os helpers de classe recebem tanto um Hash/instância de settings/options não `nil` quanto qualquer argumento nomeado não `nil`.
- **Exemplo:**

```ruby
CnpjUtils.new({ formatter: {} }, generator: CnpjGen::CnpjGenerator.new)
# raises CnpjUtils::CnpjUtilsInvalidArgumentCombinationException
```

- **Como capturar:**

```ruby
rescue CnpjUtils::CnpjUtilsInvalidArgumentCombinationException
  # exatamente este modo de falha

rescue BrUtilsCommons::BrUtilsArgumentError
  # ancestral mais amplo que cobre esta família
```

##### `CnpjUtils::CnpjUtilsTypeMismatchError`

- **Herança:** `CnpjUtils::CnpjUtilsTypeMismatchError < CnpjUtils::CnpjUtilsTypeError < BrUtilsCommons::CnpjUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — o chamador passou um valor de tipo incorreto.
- **Quando é lançado:** Lançado quando `CnpjUtils.new` recebe um argumento `settings` não `nil` que não é um `Hash`.
- **Exemplo:**

```ruby
CnpjUtils.new('not-a-hash')   # raises CnpjUtils::CnpjUtilsTypeMismatchError
CnpjUtils.new(false)          # raises CnpjUtils::CnpjUtilsTypeMismatchError
```

- **Como capturar:**

```ruby
rescue CnpjUtils::CnpjUtilsTypeMismatchError
  # exatamente este modo de falha

rescue CnpjUtils::CnpjUtilsTypeError
  # ancestral mais amplo que cobre esta família
```

##### Granularidade de captura

Cada nível é mostrado como um exemplo independente (não os combine em uma única escada de `rescue` — um tratamento nativo amplo tornaria cláusulas mais estreitas inalcançáveis).

```ruby
require 'cnpj-utilities'

# 1) Classe nativa — captura erros de uso incorreto desse tipo, inclusive erros de fora da biblioteca.
begin
  CnpjUtils.new('not-a-hash')
rescue TypeError
  # `CnpjUtils::CnpjUtilsTypeMismatchError` e qualquer outro TypeError (da biblioteca ou não)
end
```

```ruby
require 'cnpj-utilities'

# 1) Classe nativa — captura erros de uso incorreto desse tipo, inclusive erros de fora da biblioteca.
begin
  CnpjUtils.new({ formatter: {} }, generator: CnpjGen::CnpjGenerator.new)
rescue ArgumentError
  # `CnpjUtils::CnpjUtilsInvalidArgumentCombinationException` e qualquer outro ArgumentError (da biblioteca ou não)
end
```

```ruby
require 'cnpj-utilities'

# 2) Ancestral de domínio do pacote — este pacote não define folhas de domínio.
# Falhas de domínio de outros pacotes BR Utils são capturadas por
# BrUtilsCommons::BrUtilsException.
begin
  CnpjUtils.new({ formatter: {} }, generator: CnpjGen::CnpjGenerator.new)
rescue BrUtilsCommons::BrUtilsException
  # falhas de domínio de outros pacotes BR Utils (não lançadas por este pacote)
end
```

```ruby
require 'cnpj-utilities'

# 3) BrUtilsCommons::Error — captura tudo que qualquer pacote BR Utils lança, independente da ancestralidade nativa.
begin
  CnpjUtils.new({ formatter: {} }, generator: CnpjGen::CnpjGenerator.new)
rescue BrUtilsCommons::Error
  # todo erro customizado que inclui BrUtilsCommons::Error
end
```

```ruby
require 'cnpj-utilities'

# 4) Classe folha específica — captura apenas aquele modo de falha exato.
begin
  CnpjUtils.new({ formatter: {} }, generator: CnpjGen::CnpjGenerator.new)
rescue CnpjUtils::CnpjUtilsInvalidArgumentCombinationException
  # apenas CnpjUtils::CnpjUtilsInvalidArgumentCombinationException
end
```

##### Atributos notáveis

Atributos estruturados em erros lançados ou construídos:

- `CnpjUtils::CnpjUtilsTypeMismatchError`: `actual_input`, `actual_type`, `expected_type`

##### Propagado dos pacotes incluídos

Os erros de componentes mantêm seus namespaces de pacote e propagam sem alteração pela fachada (e via APIs aninhadas / irmãs na raiz). Todo erro customizado inclui `BrUtilsCommons::Error` para captura ampla. Dados CPF/CNPJ inválidos em `#is_valid` retornam `false` (sem exceção de domínio). Falhas de comprimento na formatação **não** são lançadas por `#format` — são entregues a **`on_fail`** como a exceção de comprimento de entrada do pacote (o `on_fail` padrão retorna `''`).

A tabela abaixo lista as classes propagadas; consulte o README de cada pacote incluído para entradas completas em cinco partes e exemplos.

| Class | Herda de | Categoria | Condição de disparo |
|---|---|---|---|
| `CnpjFmt::CnpjFormatterInputTypeError` | `CnpjFmt::CnpjFormatterTypeError < TypeError` | Uso incorreto da API | Lançado quando a entrada de CNPJ não é uma `String` ou um `Array` de strings. |
| `CnpjFmt::CnpjFormatterInvalidArgumentCombinationException` | `BrUtilsCommons::BrUtilsArgumentError < ArgumentError` | Uso incorreto da API | Lançado quando os pontos de entrada do formatador CnpjFmt recebem tanto uma instância/Hash de opções quanto qualquer argumento nomeado não `nil`. |
| `CnpjFmt::CnpjFormatterOptionsTypeError` | `CnpjFmt::CnpjFormatterTypeError < TypeError` | Uso incorreto da API | Lançado quando uma opção de formatação de CNPJ ou o resultado do callback `on_fail` tem um tipo inválido. |
| `CnpjFmt::CnpjFormatterInputLengthException` | `CnpjFmt::CnpjFormatterException < RangeError` | Erro de domínio | Construído (não lançado) quando a entrada de CNPJ saneada não contém exatamente 14 caracteres e então passado para `on_fail`. |
| `CnpjFmt::CnpjFormatterOptionsForbiddenKeyCharacterException` | `CnpjFmt::CnpjFormatterException < RangeError` | Erro de domínio | Lançado quando uma opção de chave de formatação de CNPJ contém um caractere não permitido. |
| `CnpjFmt::CnpjFormatterOptionsHiddenRangeInvalidException` | `CnpjFmt::CnpjFormatterException < RangeError` | Erro de domínio | Lançado quando `hidden_start` ou `hidden_end` fica fora da faixa válida de índices `0`–`13` para formatação de CNPJ. |
| `CnpjGen::CnpjGeneratorInvalidArgumentCombinationException` | `BrUtilsCommons::BrUtilsArgumentError < ArgumentError` | Uso incorreto da API | Lançado quando os pontos de entrada do gerador recebem tanto uma instância/Hash de opções quanto qualquer argumento nomeado não `nil`. |
| `CnpjGen::CnpjGeneratorOptionsTypeError` | `CnpjGen::CnpjGeneratorTypeError < TypeError` | Uso incorreto da API | Lançado quando uma opção do gerador de CNPJ tem um tipo inválido. |
| `CnpjGen::CnpjGeneratorOptionPrefixInvalidException` | `CnpjGen::CnpjGeneratorException < RangeError` | Erro de domínio | Lançado quando `prefix` é inelegível (base ID zerado, branch ID zerado ou 12 dígitos repetidos). |
| `CnpjGen::CnpjGeneratorOptionTypeInvalidException` | `CnpjGen::CnpjGeneratorException < RangeError` | Erro de domínio | Lançado quando `type` não é um dos valores permitidos (`alphabetic`, `alphanumeric`, `numeric`). |
| `CnpjVal::CnpjValidatorInputTypeError` | `CnpjVal::CnpjValidatorTypeError < TypeError` | Uso incorreto da API | Lançado quando a entrada CNPJ não é uma `String` ou um `Array` de strings. |
| `CnpjVal::CnpjValidatorInvalidArgumentCombinationException` | `BrUtilsCommons::BrUtilsArgumentError < ArgumentError` | Uso incorreto da API | Lançado quando os pontos de entrada do validador recebem tanto uma instância/Hash de opções quanto qualquer argumento nomeado não `nil`. |
| `CnpjVal::CnpjValidatorOptionsTypeError` | `CnpjVal::CnpjValidatorTypeError < TypeError` | Uso incorreto da API | Lançado quando uma opção do validador de CNPJ tem um tipo inválido. |
| `CnpjVal::CnpjValidatorOptionTypeInvalidException` | `CnpjVal::CnpjValidatorException < RangeError` | Erro de domínio | Lançado quando `type` não é um dos valores permitidos (`alphanumeric`, `numeric`). |

Referências dos pacotes incluídos: [`cnpj-fmt`](../cnpj-fmt/README.pt.md), [`cnpj-gen`](../cnpj-gen/README.pt.md), [`cnpj-val`](../cnpj-val/README.pt.md).

### Pacotes incluídos

| Pacote | Principais recursos | README |
|--------|---------------------|--------|
| [`cnpj-fmt`](https://rubygems.org/gems/cnpj-fmt) | `CnpjFmt::CnpjFormatter`, `CnpjFmt::CnpjFormatterOptions`, `CnpjFmt.cnpj_fmt` | [docs](../cnpj-fmt/README.pt.md) |
| [`cnpj-gen`](https://rubygems.org/gems/cnpj-gen) | `CnpjGen::CnpjGenerator`, `CnpjGen::CnpjGeneratorOptions`, `CnpjGen.cnpj_gen` | [docs](../cnpj-gen/README.pt.md) |
| [`cnpj-val`](https://rubygems.org/gems/cnpj-val) | `CnpjVal::CnpjValidator`, `CnpjVal::CnpjValidatorOptions`, `CnpjVal.cnpj_val` | [docs](../cnpj-val/README.pt.md) |

Todos os pacotes acima são instalados como dependências de **`cnpj-utilities`**. Para tabelas de opções exaustivas, listas de exceções e comportamento em casos extremos, consulte o README de cada pacote.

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
