![br-utilities para Ruby](https://br-utils.vercel.app/img/cover_br-utils.jpg)

> 🚀 **Suporte total ao [novo formato alfanumérico de CNPJ](https://github.com/user-attachments/files/23937961/calculodvcnpjalfanaumerico.pdf).**

> 🌎 [Access documentation in English](./README.md)

Kit em Ruby para as principais operações com dados brasileiros: CPF (Cadastro de Pessoa Física) e CNPJ (Cadastro Nacional da Pessoa Jurídica). Envolve [`cpf-utilities`](https://rubygems.org/gems/cpf-utilities) e [`cnpj-utilities`](https://rubygems.org/gems/cnpj-utilities) em uma única classe fachada (`BrUtils`).

## Suporte a Ruby

| ![Ruby 3.1](https://img.shields.io/badge/Ruby-3.1-CC342D?logo=ruby&logoColor=white) | ![Ruby 3.2](https://img.shields.io/badge/Ruby-3.2-CC342D?logo=ruby&logoColor=white) | ![Ruby 3.3](https://img.shields.io/badge/Ruby-3.3-CC342D?logo=ruby&logoColor=white) | ![Ruby 3.4](https://img.shields.io/badge/Ruby-3.4-CC342D?logo=ruby&logoColor=white) | ![Ruby 4.0](https://img.shields.io/badge/Ruby-4.0-CC342D?logo=ruby&logoColor=white) |
| --- | --- | --- | --- | --- |
| Passing ✔ | Passing ✔ | Passing ✔ | Passing ✔ | Passing ✔ |

Requer Ruby **≥ 3.1** (veja `required_ruby_version` no gemspec).

## Recursos

- ✅ **API unificada de alto nível**: Helpers de classe `BrUtils.cpf` / `.cnpj` encaminham para `BrUtils::DEFAULT.cpf` / `.cnpj`; cada domínio oferece `format`, `generate` e `is_valid`
- ✅ **Domínios empacotados**: [`cpf-utilities`](https://rubygems.org/gems/cpf-utilities) e [`cnpj-utilities`](https://rubygems.org/gems/cnpj-utilities) instalados juntos
- ✅ **CNPJ alfanumérico**: Suporte completo ao novo formato alfanumérico de CNPJ (a partir de 2026)
- ✅ **Instância reutilizável**: Classe `BrUtils` com configurações padrão opcionais de CPF e CNPJ (mapeamentos aninhados, kwargs planos de componentes ou instâncias prontas de utils)
- ✅ **Acesso em dois níveis**: Prefira atalhos de classes principais na raiz da fachada (`BrUtils::CpfFormatter`, `BrUtils::CnpjValidator`, …); Options, helpers e erros ficam nos módulos aninhados (`BrUtils::CpfFmt`, `BrUtils::CnpjUtils`, …). Os irmãos na raiz (`CpfUtils`, `CnpjUtils`, `CpfFmt`, …) continuam funcionando
- ✅ **Sobrescritas por chamada**: Configure padrões na fachada / utils de domínio; sobrescreva opções em uma única chamada de `format` / `generate` / `is_valid`
- ✅ **Tratamento de erros**: Erros de domínio propagam inalterados dos pacotes incluídos; esta gem define `BrUtils::BrUtilsTypeMismatchError` e `BrUtils::BrUtilsInvalidArgumentCombinationException` para uso indevido da API

## Instalação

Instale a gem diretamente:

```bash
gem install br-utilities
```

Ou adicione ao seu `Gemfile` e execute `bundle install`:

```ruby
gem 'br-utilities'
```

Isso instala **`br-utilities`** junto com [`cpf-utilities`](https://rubygems.org/gems/cpf-utilities) e [`cnpj-utilities`](https://rubygems.org/gems/cnpj-utilities) (que por sua vez trazem os pacotes componentes de CPF e CNPJ). Você **não** precisa de `gem install` / linhas `gem` separados para os pacotes de domínio ao usar **`br-utilities`**.

## Require

```ruby
require 'br-utilities'
```

## Início rápido

Prefira os helpers de classe do agregador (`BrUtils.cpf` / `BrUtils.cnpj`) para chamadas pontuais — eles encaminham para `BrUtils::DEFAULT`:

```ruby
require 'br-utilities'

cpf = '12345678909'
cnpj = '03603568000195'

# CPF (pessoa física)
BrUtils.cpf.format(cpf)              # => "123.456.789-09"
BrUtils.cpf.generate(format: true)   # => ex.: "478.442.410-55"
BrUtils.cpf.is_valid('123.456.789-09') # => true

# CNPJ (pessoa jurídica)
BrUtils.cnpj.format(cnpj)            # => "03.603.568/0001-95"
BrUtils.cnpj.generate(format: true)  # => ex.: "AB.123.CDE/0001-55"
BrUtils.cnpj.is_valid('98765432000198') # => true
```

**Com agregadores de domínio:**

```ruby
require 'br-utilities'

cpf = '12345678909'
cnpj = '03603568000195'

CpfUtils.format(cpf)      # => "123.456.789-09"
CnpjUtils.format(cnpj)    # => "03.603.568/0001-95"
CpfUtils.is_valid(cpf)    # => true
CnpjUtils.is_valid(cnpj)  # => true
```

**Com helpers funcionais** (módulos irmãos na raiz, carregados por esta gem):

```ruby
require 'br-utilities'

cpf = '12345678909'
cnpj = '03603568000195'

CpfFmt.cpf_fmt(cpf)     # => "123.456.789-09"
CpfVal.cpf_val(cpf)     # => true
CnpjFmt.cnpj_fmt(cnpj)  # => "03.603.568/0001-95"
CnpjVal.cnpj_val(cnpj)  # => true
```

## Utilização

Você pode trabalhar destas formas equivalentes:

1. **`BrUtils.cpf` / `.cnpj`** — helpers de classe para chamadas rápidas (encaminham para `DEFAULT`).
2. **`BrUtils::DEFAULT`** — singleton compartilhado mutável (o mesmo objeto usado pelos helpers de classe; em todo o processo / não isolado por thread).
3. **`BrUtils.new`** — instância configurável com padrões compartilhados entre os domínios CPF e CNPJ.
4. **Agregadores de domínio** — `CpfUtils` / `CnpjUtils` (ou `BrUtils::CpfUtils` / `BrUtils::CnpjUtils`) diretamente.
5. **Classes principais sob `BrUtils`** — `BrUtils::CpfFormatter`, `BrUtils::CnpjGenerator` e atalhos relacionados.
6. **Módulos aninhados do pacote** — Options, helpers, erros e tipos via `BrUtils::CpfFmt` / `CpfGen` / `CpfVal` / `CnpjFmt` / `CnpjGen` / `CnpjVal` / `CpfUtils` / `CnpjUtils`.
7. **Módulos irmãos na raiz** (ainda suportados) — `CpfFmt`, `CnpjUtils` e demais inalterados.

Todas as abordagens expõem as mesmas opções e comportamento dentro de cada domínio. Para tabelas de opções exaustivas e detalhes específicos de cada componente, consulte o README de cada [pacote incluído](#pacotes-incluídos).

### Helpers de classe (`BrUtils.cpf` / `.cnpj`)

Esses métodos de classe retornam as mesmas instâncias de utils de domínio que `BrUtils::DEFAULT`. Prefira-os para chamadas pontuais:

```ruby
BrUtils.cpf.format('12345678909')
BrUtils.cpf.generate(format: true)
BrUtils.cpf.is_valid('12345678909')

BrUtils.cnpj.format('03603568000195')
BrUtils.cnpj.generate(type: 'numeric')
BrUtils.cnpj.is_valid('98765432000198')
```

### `BrUtils::DEFAULT` (instância padrão)

`BrUtils::DEFAULT` é o singleton pré-construído e **mutável** por trás dos helpers de classe (paridade com a exportação padrão do JS / `br_utils` do Python). Sua configuração é **em todo o processo e compartilhada entre threads**: mutá-lo (ex.: `DEFAULT.cpf = …`) afeta chamadas subsequentes de `BrUtils.cpf` / `.cnpj` para todos os callers no processo. Prefira `BrUtils.new` ou opções por chamada para trabalho concorrente ou isolado; instâncias customizadas permanecem independentes de `DEFAULT`:

```ruby
BrUtils::DEFAULT.cpf = CpfUtils.new(formatter: { dash_key: '|' })
BrUtils.cpf.format('12345678909')   # => "123.456.789|09"

custom = BrUtils.new
custom.cpf.format('12345678909')    # => "123.456.789-09" (não afetado)
```

### `BrUtils` (classe)

Para utils de CPF ou CNPJ padrão customizados, crie sua própria instância:

```ruby
require 'br-utilities'

utils = BrUtils.new(
  cpf: {
    formatter: { hidden: true, hidden_key: '#' },
    generator: { format: true }
  },
  cnpj: {
    formatter: { hidden: true },
    generator: { type: 'numeric', format: true },
    validator: { type: 'numeric' }
  }
)

utils.cpf.format('12345678909')        # => "123.###.###-##"
utils.cpf.generate                     # => ex.: "005.265.352-88"
utils.cnpj.format('03603568000195')    # => "03.603.***/****-**"
utils.cnpj.generate                    # => ex.: "73.008.535/0005-06"

# Acessar ou substituir instâncias internas de domínio
utils.cpf    # => CpfUtils
utils.cnpj   # => CnpjUtils
```

- **`BrUtils.new(settings = nil, **keywords)`**: Configurações opcionais. Passe um `Hash` de settings com chaves `:cpf` e/ou `:cnpj`, **ou** as mesmas chaves (mais kwargs planos de componentes) como argumentos nomeados — não ambos (passar ambos lança `BrUtils::BrUtilsInvalidArgumentCombinationException`).
  - **`:cpf` / `:cnpj`**: Uma instância pronta de `CpfUtils` / `CnpjUtils` **ou** um `Hash` de configuração repassado ao construtor do utils correspondente. Dentro desse `Hash`, cada chave de recurso (`:formatter`, `:generator` e `:validator` para CNPJ) aceita um objeto de opções ou um mapeamento de valores de opção.
  - **`:cpf_formatter`**, **`:cpf_generator`**, **`:cnpj_formatter`**, **`:cnpj_generator`**, **`:cnpj_validator`**: Argumentos planos de conveniência quando apenas componentes individuais precisam de customização. São ignorados quando o argumento `:cpf` ou `:cnpj` correspondente é fornecido.
- **`#cpf`**, **`#cnpj`**: Acessores (getters e setters) das instâncias de utils de domínio. Os setters aceitam uma instância de utils, um `Hash` de configuração ou `nil` para voltar aos padrões (substitui a instância inteira; não faz merge).

Opções planas no construtor (alternativa aos mapeamentos aninhados `:cpf` / `:cnpj`):

```ruby
require 'br-utilities'

utils = BrUtils.new(
  cpf_formatter: CpfFmt::CpfFormatterOptions.new(hidden: true, hidden_key: '#'),
  cpf_generator: CpfGen::CpfGeneratorOptions.new(format: true),
  cnpj_formatter: CnpjFmt::CnpjFormatterOptions.new(hidden: true, hidden_key: '#'),
  cnpj_generator: CnpjGen::CnpjGeneratorOptions.new(format: true, type: 'numeric'),
  cnpj_validator: CnpjVal::CnpjValidatorOptions.new(type: 'numeric')
)
```

Passar um `Hash` de settings posicional junto com qualquer palavra-chave lança:

```ruby
BrUtils.new({ cpf: {} }, cnpj: CnpjUtils.new)
# lança BrUtils::BrUtilsInvalidArgumentCombinationException
```

### Padrões da instância e sobrescritas por chamada

```ruby
require 'br-utilities'

utils = BrUtils.new(
  cpf: {
    formatter: { hidden: true, hidden_key: '#' },
    generator: { format: true }
  },
  cnpj: {
    formatter: { hidden: true, hidden_key: '#' },
    generator: { format: true },
    validator: { type: 'numeric' }
  }
)

cpf = '12345678909'
cnpj = '03603568000195'

utils.cpf.format(cpf)                  # => "123.###.###-##"
utils.cpf.format(cpf, hidden: false)   # só nesta chamada: sem máscara
utils.cpf.generate(format: false)      # só nesta chamada: saída compacta

utils.cnpj.format(cnpj)                  # => "03.603.###/####-##"
utils.cnpj.format(cnpj, hidden: false)   # só nesta chamada: sem máscara
utils.cnpj.is_valid('1QB5UKALPYFP59')    # => false (validador da instância é só numérico)
utils.cnpj.is_valid(                     # => true nesta chamada
  '1QB5UKALPYFP59',
  type: 'alphanumeric'
)
```

Passar uma instância de `CnpjFmt::CnpjFormatterOptions`, `CnpjGen::CnpjGeneratorOptions` ou `CnpjVal::CnpjValidatorOptions` ao construtor de `BrUtils` armazena esse objeto por referência — mutá-lo depois afeta chamadas subsequentes sem sobrescrita por chamada.

Para alterar uma única opção aninhada sem substituir o utils de domínio inteiro, mute via os acessores de domínio (ex.: `utils.cpf.formatter.options.hidden = true`).

### Operações de CPF

Os métodos de CPF são acessados via `BrUtils.cpf`, `utils.cpf`, `CpfUtils` ou os helpers `CpfFmt` / `CpfGen` / `CpfVal`. O CPF usa a API de [`cpf-utilities`](packages/cpf-utilities/README.pt.md).

#### Formatação (`#format` / `CpfFmt.cpf_fmt`)

| Opção | Tipo | Padrão | Descrição |
|--------|------|---------|-------------|
| `hidden` | `Boolean` | `false` | Se `true`, mascara dígitos entre `hidden_start` e `hidden_end` com `hidden_key` |
| `hidden_key` | `String` | `'*'` | Caractere(s) usados para substituir dígitos mascarados |
| `hidden_start` | `Integer` | `3` | Índice inicial (0–10, inclusivo) do intervalo a ocultar |
| `hidden_end` | `Integer` | `10` | Índice final (0–10, inclusivo) do intervalo a ocultar |
| `dot_key` | `String` | `'.'` | Delimitador de ponto (ex.: em `123.456.789`) |
| `dash_key` | `String` | `'-'` | Delimitador de hífen (ex.: antes dos dígitos verificadores `…-09`) |
| `escape` | `Boolean` | `false` | Se `true`, escapa caracteres especiais HTML no resultado |
| `encode` | `Boolean` | `false` | Se `true`, codifica o resultado para URL (similar ao `encodeURIComponent` do JavaScript) |
| `on_fail` | `Proc` / invocável | retorna `''` | Callback quando o tamanho da entrada sanitizada ≠ 11; o retorno é usado como resultado |

O **`on_fail`** padrão retorna uma string vazia. Comprimento inválido **não** lança exceção em `#format`.

```ruby
require 'br-utilities'

cpf = '12345678909'

BrUtils.cpf.format(cpf)                              # => "123.456.789-09"
BrUtils.cpf.format(cpf, hidden: true, hidden_key: '#') # => "123.###.###-##"
BrUtils.cpf.format(cpf, dot_key: '', dash_key: '_')  # => "123456789_09"

CpfFmt.cpf_fmt(cpf, hidden: true)                    # => "123.***.***-**"
```

#### Geração (`#generate` / `CpfGen.cpf_gen`)

| Opção | Tipo | Padrão | Descrição |
|--------|------|---------|-------------|
| `format` | `Boolean` | `false` | Se `true`, retorna o CPF gerado no formato padrão (`000.000.000-00`) |
| `prefix` | `String` | `''` | String parcial inicial (0–9 dígitos). Não dígitos são removidos; caracteres faltantes são gerados e os dígitos verificadores calculados. Prefixos com mais de 9 dígitos são truncados silenciosamente. |

Regras de prefixo: a base (primeiros 9 dígitos) não pode ser toda zeros; 9 dígitos repetidos (ex.: `999999999`) não são permitidos.

```ruby
require 'br-utilities'

BrUtils.cpf.generate                       # => ex.: "11508890048"
BrUtils.cpf.generate(format: true)         # => ex.: "661.134.831-00"
BrUtils.cpf.generate(prefix: '123456789')  # => "12345678909"
CpfGen.cpf_gen(prefix: '123456789', format: true) # => "123.456.789-09"
```

#### Validação (`#is_valid` / `CpfVal.cpf_val`)

Aceita CPF formatado ou não (ou um `Array` de strings). Retorna **`true`** ou **`false`** sem lançar exceção para CPF inválido. Não há opções de validador.

```ruby
require 'br-utilities'

BrUtils.cpf.is_valid('12345678909')      # => true
BrUtils.cpf.is_valid('123.456.789-09')   # => true
BrUtils.cpf.is_valid('12345678900')      # => false
CpfVal.cpf_val('12345678909')            # => true
```

### Operações de CNPJ

Os métodos de CNPJ são acessados via `BrUtils.cnpj`, `utils.cnpj`, `CnpjUtils` ou os helpers `CnpjFmt` / `CnpjGen` / `CnpjVal`. O CNPJ usa a API de [`cnpj-utilities`](packages/cnpj-utilities/README.pt.md).

#### Formatação (`#format` / `CnpjFmt.cnpj_fmt`)

| Opção | Tipo | Padrão | Descrição |
|--------|------|---------|-------------|
| `hidden` | `Boolean` | `false` | Se `true`, mascara caracteres entre `hidden_start` e `hidden_end` com `hidden_key` |
| `hidden_key` | `String` | `'*'` | Caractere(s) usados para substituir caracteres mascarados |
| `hidden_start` | `Integer` | `5` | Índice inicial (0–13, inclusivo) do intervalo a ocultar |
| `hidden_end` | `Integer` | `13` | Índice final (0–13, inclusivo) do intervalo a ocultar |
| `dot_key` | `String` | `'.'` | Delimitador de ponto (ex.: em `12.345.678`) |
| `slash_key` | `String` | `'/'` | Delimitador de barra (ex.: antes da filial `…/0001-90`) |
| `dash_key` | `String` | `'-'` | Delimitador de hífen (ex.: antes dos dígitos verificadores `…-90`) |
| `escape` | `Boolean` | `false` | Se `true`, escapa caracteres especiais HTML no resultado |
| `encode` | `Boolean` | `false` | Se `true`, codifica o resultado para URL (similar ao `encodeURIComponent` do JavaScript) |
| `on_fail` | `Proc` / invocável | retorna `''` | Callback quando o tamanho da entrada sanitizada ≠ 14; o retorno é usado como resultado |

O **`on_fail`** padrão retorna uma string vazia. Tipos de entrada incorretos lançam **`CnpjFmt::CnpjFormatterInputTypeError`**.

```ruby
require 'br-utilities'

cnpj = '03603568000195'

BrUtils.cnpj.format(cnpj)              # => "03.603.568/0001-95"
BrUtils.cnpj.format('12ABC34500DE99')  # => "12.ABC.345/00DE-99"
BrUtils.cnpj.format(                   # => "03.603.###/####-##"
  cnpj,
  hidden: true,
  hidden_key: '#'
)
BrUtils.cnpj.format(                   # => "03603568|0001_95"
  cnpj,
  dot_key: '',
  slash_key: '|',
  dash_key: '_'
)

CnpjFmt.cnpj_fmt(cnpj)                 # => "03.603.568/0001-95"
```

#### Geração (`#generate` / `CnpjGen.cnpj_gen`)

| Opção | Tipo | Padrão | Descrição |
|--------|------|---------|-------------|
| `format` | `Boolean` | `false` | Se `true`, retorna o CNPJ gerado no formato padrão (`00.000.000/0000-00`) |
| `prefix` | `String` | `''` | String parcial inicial (0–12 caracteres alfanuméricos). Caracteres faltantes são gerados e os dígitos verificadores calculados. |
| `type` | `String` | `'alphanumeric'` | Conjunto de caracteres para a parte gerada aleatoriamente: `'numeric'`, `'alphabetic'` ou `'alphanumeric'`. **Os dígitos verificadores são sempre numéricos.** |

Regras de prefixo: o ID base (primeiros 8 caracteres) e o ID da filial (caracteres 9–12) não podem ser todos zeros; 12 dígitos repetidos (ex.: `111111111111`) também não são permitidos.

```ruby
require 'br-utilities'

BrUtils.cnpj.generate               # => ex.: "1GJTR3J3XSSA96"
BrUtils.cnpj.generate(format: true) # => ex.: "V1.J0V.8WE/DVZ7-50"
BrUtils.cnpj.generate(              # => ex.: "12345678855883"
  prefix: '12345678',
  type: 'numeric'
)
CnpjGen.cnpj_gen(type: 'numeric')   # => ex.: "65453043000178"
```

#### Validação (`#is_valid` / `CnpjVal.cnpj_val`)

| Opção | Tipo | Padrão | Descrição |
|--------|------|---------|-------------|
| `case_sensitive` | `Boolean` | `true` | Se `false`, letras minúsculas são aceitas para CNPJ alfanumérico (a entrada é convertida para maiúsculas antes da validação). |
| `type` | `String` | `'alphanumeric'` | `'numeric'`: apenas dígitos (0–9); `'alphanumeric'`: dígitos e letras (0–9, A–Z). |

```ruby
require 'br-utilities'

BrUtils.cnpj.is_valid('98765432000198')   # => true
BrUtils.cnpj.is_valid('98765432000199')   # => false
BrUtils.cnpj.is_valid('1QB5UKALPYFP59')   # => true
BrUtils.cnpj.is_valid('1QB5UKALpyfp59')   # => false
BrUtils.cnpj.is_valid(                     # => true
  '1QB5UKALpyfp59',
  case_sensitive: false
)
BrUtils.cnpj.is_valid(                     # => false
  '1QB5UKALPYFP59',
  type: 'numeric'
)

CnpjVal.cnpj_val('98765432000198')                         # => true
CnpjVal.cnpj_val('1QB5UKALpyfp59', case_sensitive: false)  # => true
CnpjVal.cnpj_val('1QB5UKALPYFP59', type: 'numeric')        # => false
```

CNPJ inválido retorna **`false`** sem lançar exceção. Tipos de entrada incorretos lançam **`CnpjVal::CnpjValidatorInputTypeError`**.

### Agregadores de domínio (isolados)

Use `CpfUtils` ou `CnpjUtils` diretamente quando precisar de apenas um domínio:

```ruby
require 'br-utilities'

cpf_utils = CpfUtils.new(
  formatter: { hidden: true },
  generator: { format: true }
)

cnpj_utils = CnpjUtils.new(
  formatter: { hidden: true },
  generator: { format: true },
  validator: { type: 'numeric' }
)

cpf_utils.format('12345678909')       # => "123.***.***-**"
cnpj_utils.format('03603568000195')   # => "03.603.***/****-**"
```

### Acessando componentes

Cada agregador de domínio expõe seu formatador, gerador e validador internos:

```ruby
require 'br-utilities'

utils = BrUtils.new

utils.cpf.formatter.format('12345678909', hidden: true)  # => "123.***.***-**"
utils.cpf.generator.generate(format: true)               # => ex.: "545.507.690-68"
utils.cpf.validator.is_valid('12345678909')              # => true

utils.cnpj.formatter.format('12ABC34500DE99')            # => "12.ABC.345/00DE-99"
utils.cnpj.generator.generate(format: true)              # => ex.: "8O.BE5.2KL/UI0Y-06"
utils.cnpj.validator.is_valid('03603568000195')          # => true
```

### Usando classes componentes e módulos aninhados

Caminhos preferidos após `require 'br-utilities'`:

```ruby
require 'br-utilities'

# Classes principais na raiz da fachada
formatter = BrUtils::CpfFormatter.new(hidden: true)
generator = BrUtils::CnpjGenerator.new(type: 'numeric')
validator = BrUtils::CnpjValidator.new

formatter.format('12345678909')   # => "123.***.***-**"

# Options, helpers e erros nos módulos aninhados do pacote
options = BrUtils::CpfFmt::CpfFormatterOptions.new(dash_key: '|')
BrUtils::CpfFmt.cpf_fmt('12345678909')   # => "123.456.789-09"

begin
  BrUtils::CnpjFmt.cnpj_fmt(12_345)
rescue BrUtils::CnpjFmt::CnpjFormatterInputTypeError
  # tipo de entrada incorreto
end
```

Os irmãos na raiz continuam suportados (os mesmos objetos dos nests):

```ruby
CpfFmt.cpf_fmt('12345678909', dash_key: '|')   # => "123.456.789|09"
CpfGen.cpf_gen(format: true)                   # => ex.: "478.442.410-55"
CpfVal.cpf_val('12345678909')                  # => true
CnpjFmt.cnpj_fmt('01ABC234000X56', slash_key: '|') # => "01.ABC.234|000X-56"
CnpjGen.cnpj_gen(type: 'numeric')              # => ex.: "65453043000178"
CnpjVal.cnpj_val('9JN7MGLJZXIO50')             # => true
```

Consulte [`cpf-utilities`](packages/cpf-utilities/README.pt.md) e [`cnpj-utilities`](packages/cnpj-utilities/README.pt.md) para detalhes completos de opções e erros.

### Misturando estilos

Use `BrUtils` onde uma configuração compartilhada ajuda, e componentes ou helpers isolados em outros pontos — são as mesmas classes subjacentes:

```ruby
require 'br-utilities'

utils = BrUtils.new(cnpj: { validator: { type: 'numeric' } })

# Via fachada
utils.cpf.format('12345678909')   # => "123.456.789-09"

# Via componente retornado pela fachada
utils.cnpj.formatter.format('12ABC34500DE99')   # => "12.ABC.345/00DE-99"

# Via instância de componente separada
BrUtils::CnpjFormatter.new.format('03603568000195')   # => "03.603.568/0001-95"

# Via helpers funcionais
CpfFmt.cpf_fmt('12345678909')           # => "123.456.789-09"
CnpjVal.cnpj_val('98.765.432/0001-98')  # => true
```

## API

### Exportações

Após `require 'br-utilities'`:

- **`BrUtils`**: Classe fachada para criar uma instância com configurações opcionais dos utils de CPF e CNPJ.
- **`BrUtils.cpf` / `.cnpj`**: Helpers de classe que encaminham para os acessores de domínio de `BrUtils::DEFAULT`.
- **`BrUtils::DEFAULT`**: Instância pré-construída e mutável de `BrUtils` (o mesmo objeto usado pelos helpers de classe). Em todo o processo / compartilhada entre threads — prefira `BrUtils.new` ou opções por chamada sob concorrência.
- **`BrUtils::VERSION`**: String da versão da gem.
- **Atalhos de classes principais**: `BrUtils::CpfFormatter`, `BrUtils::CpfFormatterOptions`, `BrUtils::CpfGenerator`, `BrUtils::CpfGeneratorOptions`, `BrUtils::CpfValidator`, `BrUtils::CnpjFormatter`, `BrUtils::CnpjFormatterOptions`, `BrUtils::CnpjGenerator`, `BrUtils::CnpjGeneratorOptions`, `BrUtils::CnpjValidator`, `BrUtils::CnpjValidatorOptions` (os mesmos objetos das classes irmãs).
- **Módulos aninhados do pacote**: `BrUtils::CpfUtils`, `BrUtils::CnpjUtils`, `BrUtils::CpfFmt`, `BrUtils::CpfGen`, `BrUtils::CpfVal`, `BrUtils::CnpjFmt`, `BrUtils::CnpjGen`, `BrUtils::CnpjVal` — superfície completa dos irmãos (Options, helpers, erros, tipos).
- **Módulos irmãos na raiz** (ainda suportados): `CpfUtils`, `CnpjUtils`, `CpfFmt`, `CpfGen`, `CpfVal`, `CnpjFmt`, `CnpjGen`, `CnpjVal` — os mesmos objetos dos nests.

### Erros e exceções

`BrUtils` define apenas erros de uso incorreto da API para as regras de argumentos desta gem. Erros de componentes são lançados pelos pacotes incluídos e propagam sem alteração; todo erro customizado inclui o módulo marcador compartilhado `BrUtilsCommons::Error`.

Os erros compartilham a hierarquia comum dos pacotes BR Utils: erros de tipo descendem de `BrUtilsCommons::BrUtilsTypeError` (`TypeError`), erros de combinação de argumentos descendem de `BrUtilsCommons::BrUtilsArgumentError` (`ArgumentError`) e erros de domínio descendem de `BrUtilsCommons::BrUtilsException` (`RangeError`). `rescue BrUtilsCommons::Error` captura todo erro customizado de todos os pacotes BR Utils.

Esta gem **não** define erros de domínio próprios — falhas de domínio vêm apenas dos [pacotes incluídos](#propagado-dos-pacotes-incluídos) e mantêm os namespaces desses pacotes. Falhas de comprimento na formatação são entregues a `on_fail` (não lançadas); dados inválidos em `#is_valid` retornam `false`.

Os erros definidos por esta gem são apenas de **uso incorreto da API** (tipo errado ou combinação inválida de argumentos). Eles vivem em `BrUtilsCommons` e são reexportados sob o namespace `BrUtils` como os mesmos objetos de classe, junto com os aliases de raiz `BrUtils::BrUtilsException`, `BrUtils::BrUtilsTypeError` e `BrUtils::BrUtilsArgumentError`. A folha de tipo incorreto de settings preserva a mensagem legada `"BrUtils settings must be a Hash. Got <Class>."`. Esta gem **não** define folhas de domínio próprias.

##### Resumo

| Class | Herda de | Categoria | Condição de disparo |
|---|---|---|---|
| `BrUtils::BrUtilsInvalidArgumentCombinationException` | `BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (+ `include BrUtilsCommons::Error`) | Uso incorreto da API | Lançado quando `BrUtils.new` recebe tanto um `Hash` de settings não `nil` quanto qualquer argumento nomeado não `nil` ao mesmo tempo. |
| `BrUtils::BrUtilsTypeMismatchError` | `BrUtilsCommons::BrUtilsTypeError < TypeError` (+ `include BrUtilsCommons::Error`) | Uso incorreto da API | Lançado quando `BrUtils.new` recebe um argumento `settings` não `nil` que não é um `Hash`. |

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

##### `BrUtils::BrUtilsException`

- **Herança:** `BrUtils::BrUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Erro de domínio — alias de namespace para a raiz de domínio compartilhada; esta gem não define folhas de domínio próprias.
- **Quando é lançado:** Não é lançado diretamente por esta gem; falhas de domínio dos pacotes incluídos descendem deste alias.
- **Exemplo:** Prefira uma folha de componente incluída, como `CpfFmt::CpfFormatterOptionsHiddenRangeInvalidException`.
- **Como capturar:**

```ruby
rescue BrUtils::BrUtilsException
  # toda falha de domínio dos pacotes CPF e CNPJ incluídos
```

##### `BrUtils::BrUtilsTypeError`

- **Herança:** `BrUtils::BrUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — alias de namespace para a raiz compartilhada de erros de tipo.
- **Quando é lançado:** Não é lançado diretamente; a folha de tipo incorreto desta gem e os erros de tipo dos componentes incluídos descendem deste alias.
- **Exemplo:** Prefira uma folha concreta, como `BrUtils::BrUtilsTypeMismatchError`.
- **Como capturar:**

```ruby
rescue BrUtils::BrUtilsTypeError
  # toda violação de contrato de tipo entre pacotes BR Utils
```

##### `BrUtils::BrUtilsArgumentError`

- **Herança:** `BrUtils::BrUtilsArgumentError < BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — alias de namespace para a raiz compartilhada de combinação inválida de argumentos.
- **Quando é lançado:** Não é lançado diretamente; a folha de combinação de argumentos desta gem e as folhas dos componentes incluídos descendem deste alias.
- **Exemplo:** Prefira `BrUtils::BrUtilsInvalidArgumentCombinationException`.
- **Como capturar:**

```ruby
rescue BrUtils::BrUtilsArgumentError
  # todo erro de combinação inválida de argumentos entre pacotes BR Utils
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

##### `BrUtils::BrUtilsInvalidArgumentCombinationException`

- **Herança:** `BrUtils::BrUtilsInvalidArgumentCombinationException < BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — o chamador misturou padrões de argumentos mutuamente exclusivos.
- **Quando é lançado:** Lançado quando `BrUtils.new` recebe tanto um `Hash` de settings não `nil` quanto qualquer argumento nomeado não `nil` ao mesmo tempo.
- **Exemplo:**

```ruby
BrUtils.new({ cpf: {} }, cnpj: CnpjUtils.new)
# raises BrUtils::BrUtilsInvalidArgumentCombinationException
```

- **Como capturar:**

```ruby
rescue BrUtils::BrUtilsInvalidArgumentCombinationException
  # exatamente este modo de falha

rescue BrUtilsCommons::BrUtilsArgumentError
  # ancestral mais amplo que cobre esta família
```

##### `BrUtils::BrUtilsTypeMismatchError`

- **Herança:** `BrUtils::BrUtilsTypeMismatchError < BrUtilsCommons::BrUtilsTypeError < TypeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — o chamador passou um valor de tipo incorreto.
- **Quando é lançado:** Lançado quando `BrUtils.new` recebe um argumento `settings` não `nil` que não é um `Hash`.
- **Exemplo:**

```ruby
BrUtils.new('not-a-hash')   # raises BrUtils::BrUtilsTypeMismatchError
BrUtils.new(false)          # raises BrUtils::BrUtilsTypeMismatchError
```

- **Como capturar:**

```ruby
rescue BrUtils::BrUtilsTypeMismatchError
  # exatamente este modo de falha

rescue BrUtilsCommons::BrUtilsTypeError
  # ancestral mais amplo que cobre esta família
```

##### Granularidade de captura

Cada nível é mostrado como um exemplo independente (não os combine em uma única escada de `rescue` — um tratamento nativo amplo tornaria cláusulas mais estreitas inalcançáveis).

```ruby
require 'br-utilities'

# 1) Classe nativa — captura erros de uso incorreto desse tipo, inclusive erros de fora da biblioteca.
begin
  BrUtils.new('not-a-hash')
rescue TypeError
  # `BrUtils::BrUtilsTypeMismatchError` e qualquer outro TypeError (da biblioteca ou não)
end
```

```ruby
require 'br-utilities'

# 1) Classe nativa — captura erros de uso incorreto desse tipo, inclusive erros de fora da biblioteca.
begin
  BrUtils.new({ cpf: {} }, cnpj: CnpjUtils.new)
rescue ArgumentError
  # `BrUtils::BrUtilsInvalidArgumentCombinationException` e qualquer outro ArgumentError (da biblioteca ou não)
end
```

```ruby
require 'br-utilities'

# 2) Ancestral de domínio do pacote — este pacote não define folhas de domínio.
# Falhas de domínio de outros pacotes BR Utils são capturadas por
# BrUtilsCommons::BrUtilsException.
begin
  BrUtils.new({ cpf: {} }, cnpj: CnpjUtils.new)
rescue BrUtilsCommons::BrUtilsException
  # falhas de domínio de outros pacotes BR Utils (não lançadas por este pacote)
end
```

```ruby
require 'br-utilities'

# 3) BrUtilsCommons::Error — captura tudo que qualquer pacote BR Utils lança, independente da ancestralidade nativa.
begin
  BrUtils.new({ cpf: {} }, cnpj: CnpjUtils.new)
rescue BrUtilsCommons::Error
  # todo erro customizado que inclui BrUtilsCommons::Error
end
```

```ruby
require 'br-utilities'

# 4) Classe folha específica — captura apenas aquele modo de falha exato.
begin
  BrUtils.new({ cpf: {} }, cnpj: CnpjUtils.new)
rescue BrUtils::BrUtilsInvalidArgumentCombinationException
  # apenas BrUtils::BrUtilsInvalidArgumentCombinationException
end
```

##### Atributos notáveis

Atributos estruturados em erros lançados ou construídos:

- `BrUtils::BrUtilsTypeMismatchError`: `actual_input`, `actual_type`, `expected_type`

##### Propagado dos pacotes incluídos

Os erros de componentes mantêm seus namespaces de pacote e propagam sem alteração pela fachada (e via APIs aninhadas / irmãs na raiz). Todo erro customizado inclui `BrUtilsCommons::Error` para captura ampla. Dados CPF/CNPJ inválidos em `#is_valid` retornam `false` (sem exceção de domínio). Falhas de comprimento na formatação **não** são lançadas por `#format` — são entregues a **`on_fail`** como a exceção de comprimento de entrada do pacote (o `on_fail` padrão retorna `''`).

A tabela abaixo lista as classes propagadas; consulte o README de cada pacote incluído para entradas completas em cinco partes e exemplos.

| Class | Herda de | Categoria | Condição de disparo |
|---|---|---|---|
| `CpfUtils::CpfUtilsInvalidArgumentCombinationException` | `BrUtilsCommons::BrUtilsArgumentError < ArgumentError` | Uso incorreto da API | Lançado quando `CpfUtils.new`, `#format`, `#generate` ou os helpers de classe recebem tanto um Hash/instância de settings/options não `nil` quanto qualquer argumento nomeado não `nil`. |
| `CpfUtils::CpfUtilsTypeMismatchError` | `CpfUtils::CpfUtilsTypeError < TypeError` | Uso incorreto da API | Lançado quando `CpfUtils.new` recebe um argumento `settings` não `nil` que não é um `Hash`. |
| `CnpjUtils::CnpjUtilsInvalidArgumentCombinationException` | `BrUtilsCommons::BrUtilsArgumentError < ArgumentError` | Uso incorreto da API | Lançado quando `CnpjUtils.new`, `#format`, `#generate`, `#is_valid` ou os helpers de classe recebem tanto um Hash/instância de settings/options não `nil` quanto qualquer argumento nomeado não `nil`. |
| `CnpjUtils::CnpjUtilsTypeMismatchError` | `CnpjUtils::CnpjUtilsTypeError < TypeError` | Uso incorreto da API | Lançado quando `CnpjUtils.new` recebe um argumento `settings` não `nil` que não é um `Hash`. |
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

Referências dos pacotes incluídos: [`cpf-utilities`](packages/cpf-utilities/README.pt.md), [`cnpj-utilities`](packages/cnpj-utilities/README.pt.md), [`cpf-fmt`](packages/cpf-fmt/README.pt.md), [`cpf-gen`](packages/cpf-gen/README.pt.md), [`cpf-val`](packages/cpf-val/README.pt.md), [`cnpj-fmt`](packages/cnpj-fmt/README.pt.md), [`cnpj-gen`](packages/cnpj-gen/README.pt.md), [`cnpj-val`](packages/cnpj-val/README.pt.md).

### Pacotes incluídos

| Pacote | Principais recursos | README |
|---------|----------------|--------|
| [`cpf-utilities`](https://rubygems.org/gems/cpf-utilities) | `CpfUtils`, `CpfFormatter`, `CpfGenerator`, `CpfValidator`, `CpfFmt.cpf_fmt`, `CpfGen.cpf_gen`, `CpfVal.cpf_val` | [docs](packages/cpf-utilities/README.pt.md) |
| [`cnpj-utilities`](https://rubygems.org/gems/cnpj-utilities) | `CnpjUtils`, `CnpjFormatter`, `CnpjGenerator`, `CnpjValidator`, `CnpjFmt.cnpj_fmt`, `CnpjGen.cnpj_gen`, `CnpjVal.cnpj_val` | [docs](packages/cnpj-utilities/README.pt.md) |

Todos os acima são puxados como dependências de **`br-utilities`**. Demos interativas: [CPF](https://cpf-utils.vercel.app/) e [CNPJ](https://cnpj-utils.vercel.app/).

## Contribuição e suporte

Contribuições são bem-vindas! Consulte as [Diretrizes de contribuição](https://github.com/LacusSolutions/br-utils-ruby/blob/main/CONTRIBUTING.md). Se o projeto for útil para você, considere:

- ⭐ Dar uma estrela no repositório
- 🤝 Contribuir com código
- 💡 [Sugerir novas funcionalidades](https://github.com/LacusSolutions/br-utils-ruby/issues)
- 🐛 [Reportar bugs](https://github.com/LacusSolutions/br-utils-ruby/issues)

## Licença

Este projeto está sob a licença MIT — veja o arquivo [LICENSE](https://github.com/LacusSolutions/br-utils-ruby/blob/main/LICENSE).

## Changelog

Veja o [CHANGELOG](packages/br-utilities/CHANGELOG.md) para alterações e histórico de versões.

---

Feito com ❤️ por [Lacus Solutions](https://github.com/LacusSolutions)
