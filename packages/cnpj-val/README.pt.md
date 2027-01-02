![cnpj-val para Ruby](https://br-utils.vercel.app/img/cover_cnpj-val.jpg)

> 🚀 **Suporte total ao [novo formato alfanumérico de CNPJ](https://github.com/user-attachments/files/23937961/calculodvcnpjalfanaumerico.pdf).**

> 🌎 [Access documentation in English](./README.md)

Utilitário em Ruby para validar CNPJ (Cadastro Nacional da Pessoa Jurídica).

## Recursos

- ✅ **CNPJ alfanumérico**: Valida CNPJ de 14 caracteres no formato numérico ou alfanumérico
- ✅ **Entrada flexível**: Aceita `String` ou `Array` de strings; elementos do array são concatenados na ordem
- ✅ **Agnóstico ao formato**: Remove caracteres não alfanuméricos (ou não numéricos quando `type` é `numeric`) e opcionalmente converte para maiúsculas antes de validar
- ✅ **Sensibilidade a maiúsculas opcional**: Com `case_sensitive` em `false`, letras minúsculas são aceitas para CNPJ alfanumérico
- ✅ **Sobrescrita por chamada**: Padrões da instância podem ser sobrescritos apenas naquela chamada a `is_valid`
- ✅ **Tratamento de erros**: Uso incorreto da API vs erros de domínio, com marcador `BrUtilsCommons::Error` para rescue em toda a biblioteca
- ✅ **Dependências mínimas**: [`cnpj-dv`](https://rubygems.org/gems/cnpj-dv) para cálculo dos dígitos verificadores e [`br-utils-commons`](https://rubygems.org/gems/br-utils-commons) para descrição de tipos nas mensagens de erro
- ✅ **API dupla**: Orientada a objetos (`CnpjVal::CnpjValidator`) e funcional (`CnpjVal.cnpj_val`)

## Instalação

Instale a gem diretamente:

```bash
gem install cnpj-val
```

Ou adicione ao seu `Gemfile` e execute `bundle install`:

```ruby
gem 'cnpj-val'
```

## Require

```ruby
require 'cnpj-val'
```

## Início rápido

```ruby
require 'cnpj-val'

validator = CnpjVal::CnpjValidator.new

validator.is_valid('98765432000198')       # => true
validator.is_valid('98.765.432/0001-98')   # => true
validator.is_valid('98765432000199')       # => false

validator.is_valid('1QB5UKALPYFP59')                          # => true (alfanumérico)
validator.is_valid('1QB5UKALpyfp59')                          # => false (padrão é case-sensitive)
validator.is_valid('1QB5UKALpyfp59', case_sensitive: false)   # => true

validator.is_valid('96206256120884')                    # => true (numérico)
validator.is_valid('1QB5UKALPYFP59', type: 'numeric')   # => false (letras removidas → comprimento ≠ 14)
```

Helper funcional:

```ruby
require 'cnpj-val'

CnpjVal.cnpj_val('98765432000198')       # => true
CnpjVal.cnpj_val('98.765.432/0001-98')   # => true
CnpjVal.cnpj_val('98765432000199')       # => false
```

## Utilização

Os pontos principais são a classe `CnpjVal::CnpjValidator`, a classe de opções `CnpjVal::CnpjValidatorOptions` e o helper `CnpjVal.cnpj_val`.

### `CnpjVal::CnpjValidator`

- **`initialize(options = nil, **keywords)`**: Opções padrão de validação. Quando `options` é fornecido isoladamente (instância de `CnpjVal::CnpjValidatorOptions` ou `Hash`), ele determina as opções padrão; uma instância de `CnpjVal::CnpjValidatorOptions` é armazenada por referência (mutações posteriores afetam futuras chamadas de `is_valid` que não passarem opções por chamada), enquanto um `Hash` cria uma nova instância. Quando `options` é omitido (`nil`), as opções padrão são construídas exclusivamente a partir dos argumentos nomeados (`case_sensitive:`, `type:`). Passar `options` junto com qualquer argumento nomeado não `nil` gera `CnpjVal::CnpjValidatorInvalidArgumentCombinationException`, em vez de ignorar os argumentos nomeados silenciosamente. Exemplo: `CnpjVal::CnpjValidator.new(type: 'numeric', case_sensitive: false)`.
- **`options`**: Retorna o `CnpjVal::CnpjValidatorOptions` da instância (o mesmo objeto usado internamente).
- **`is_valid(cnpj_input, options = nil, **keywords)`**: Valida um valor CNPJ.

  A entrada é normalizada para string (arrays de strings são concatenados). Quando `case_sensitive` é `false`, a string é convertida para maiúsculas antes da sanitização. Caracteres são removidos conforme `type`. Se o comprimento após sanitização não for exatamente **14**, se os dois últimos caracteres não forem dígitos ou se os dígitos verificadores não coincidirem (`CnpjDV::CnpjCheckDigits` de **`cnpj-dv`**), o método retorna `false` — nenhuma exceção é lançada por falha de validação.

  Se a entrada não for `String` nem `Array` de strings, é lançada **`CnpjVal::CnpjValidatorInputTypeError`**.

  `options` por chamada e argumentos nomeados nunca são mesclados: um `options` fornecido isoladamente sobrescreve totalmente os padrões da instância nesta chamada; caso contrário, qualquer argumento nomeado fornecido sobrescreve os padrões da instância nesta chamada. Quando nenhum dos dois é fornecido, os padrões da instância são usados como estão. Os padrões da instância nunca são alterados por uma sobrescrita pontual. Passar `options` junto com qualquer argumento nomeado não `nil` gera `CnpjVal::CnpjValidatorInvalidArgumentCombinationException`.

```ruby
require 'cnpj-val'

validator = CnpjVal::CnpjValidator.new(type: 'numeric')

validator.is_valid('98.765.432/0001-98')   # => true
validator.is_valid('1QB5UKALPYFP59')       # => false (letras removidas → comprimento ≠ 14)
validator.is_valid(                        # => true
  '1QB5UKALpyfp59',
  type: 'alphanumeric',
  case_sensitive: false
)
```

Padrões na instância; sobrescrita por chamada:

```ruby
require 'cnpj-val'

validator = CnpjVal::CnpjValidator.new(case_sensitive: false)

validator.is_valid('1qb5ukalpyfp59')                         # => true (padrões da instância)
validator.is_valid('1qb5ukalpyfp59', case_sensitive: true)   # só nesta chamada: false
validator.is_valid('1qb5ukalpyfp59')                         # => true de novo
```

### `CnpjVal::CnpjValidatorOptions`

Armazena configurações do validador (`case_sensitive`, `type`). Construa com um `Hash` opcional ou instância de `CnpjVal::CnpjValidatorOptions`, objetos extras de sobrescrita (mesclados em ordem) e/ou argumentos nomeados. Expõe acessores: `case_sensitive`, `type`.

- **`all`**: Retorna um snapshot superficial congelado (`Hash`) de todas as opções atuais.
- **`set(options)`**: Atualiza vários campos de uma vez; retorna `self`. Aceita um `Hash` ou outra instância de `CnpjVal::CnpjValidatorOptions`. Chaves omitidas mantêm o valor atual.

```ruby
require 'cnpj-val'

options = CnpjVal::CnpjValidatorOptions.new(case_sensitive: false, type: 'numeric')
options.case_sensitive                  # => false
options.type                            # => "numeric"
options.set({ type: 'alphanumeric' })   # mescla e retorna self
options.all                             # => snapshot congelado das opções atuais
```

### Helper funcional

`CnpjVal.cnpj_val` instancia um novo `CnpjVal::CnpjValidator` com os mesmos parâmetros do construtor e chama `is_valid(cnpj_input)` uma vez. Passe argumentos nomeados **ou** um `Hash`/instância de `CnpjVal::CnpjValidatorOptions` para as opções — não ambos (passar `options` com qualquer argumento nomeado não-`nil` lança `CnpjVal::CnpjValidatorInvalidArgumentCombinationException`):

```ruby
require 'cnpj-val'

CnpjVal.cnpj_val('98765432000198')                          # => true
CnpjVal.cnpj_val('1QB5UKALpyfp59', case_sensitive: false)   # => true
CnpjVal.cnpj_val('1QB5UKALPYFP59', type: 'numeric')         # => false
CnpjVal.cnpj_val('1QB5UKALpyfp59', {                        # forma com Hash
  type: 'alphanumeric',
  case_sensitive: false,
})                                                          # => true
```

### Formatos de entrada

**String:** Dígitos e/ou letras brutos, ou CNPJ já formatado (ex.: `98.765.432/0001-98`, `1Q.B5U.KAL/PYFP-59`). Caracteres são removidos conforme `type`; quando `case_sensitive` é `false`, letras são convertidas para maiúsculas antes da validação alfanumérica.

**Array de strings:** Cada elemento deve ser `String`; os valores são concatenados (ex.: por dígito, segmentos agrupados ou misturados com pontuação). Elementos que não sejam string lançam **`CnpjVal::CnpjValidatorInputTypeError`**.

```ruby
require 'cnpj-val'

CnpjVal.cnpj_val(['1', 'Q', 'B', '5', 'U', 'K', 'A', 'L', 'P', 'Y', 'F', 'P', '5', '9'])   # => true
CnpjVal.cnpj_val(['1Q.B5U', 'KAL', 'PYFP-59'])   # => true
```

### Opções de validação

| Parâmetro | Tipo | Padrão | Descrição |
|-----------|------|---------|-------------|
| `type` | `'alphanumeric'` \| `'numeric'` \| `nil` | `'alphanumeric'` | Conjunto de caracteres após sanitização: alfanumérico (`0`–`9`, `A`–`Z`, `a`–`z`) ou apenas numérico (`0`–`9`) |
| `case_sensitive` | `Boolean`, `nil` | `true` | Se `false`, letras minúsculas são convertidas para maiúsculas antes da validação alfanumérica |

CNPJ inválido (comprimento errado após sanitização, dígitos verificadores inválidos, base/filial inelegíveis `00000000` / `0000`, dígitos repetidos, caracteres não numéricos nos verificadores) retorna **`false`** — nenhuma exceção é lançada por falha de validação.

Exemplo com todas as opções:

```ruby
require 'cnpj-val'

CnpjVal.cnpj_val(
  '1QB5UKALpyfp59',
  type: 'alphanumeric',
  case_sensitive: false,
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
| `CnpjVal::CnpjValidatorInputTypeError` | `CnpjVal::CnpjValidatorTypeError < TypeError` (+ `include BrUtilsCommons::Error`) | Uso incorreto da API | Lançado quando a entrada CNPJ não é uma `String` ou um `Array` de strings. |
| `CnpjVal::CnpjValidatorInvalidArgumentCombinationException` | `BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (+ `include BrUtilsCommons::Error`) | Uso incorreto da API | Lançado quando os pontos de entrada do validador recebem tanto uma instância/Hash de opções quanto qualquer argumento nomeado não `nil`. |
| `CnpjVal::CnpjValidatorOptionsTypeError` | `CnpjVal::CnpjValidatorTypeError < TypeError` (+ `include BrUtilsCommons::Error`) | Uso incorreto da API | Lançado quando uma opção do validador de CNPJ tem um tipo inválido. |
| `CnpjVal::CnpjValidatorOptionTypeInvalidException` | `CnpjVal::CnpjValidatorException < RangeError` (+ `include BrUtilsCommons::Error`) | Erro de domínio | Lançado quando `type` não é um dos valores permitidos (`alphanumeric`, `numeric`). |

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

#### `CnpjVal::CnpjValidatorException`

- **Herança:** `CnpjVal::CnpjValidatorException < BrUtilsCommons::CnpjUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Erro de domínio — ancestral para todas as falhas de domínio de `cnpj-val`.
- **Quando é lançado:** Não é lançado diretamente; prefira lançar ou construir uma subclasse folha.
- **Exemplo:** Prefira uma subclasse folha concreta em vez de lançar `CnpjVal::CnpjValidatorException` diretamente.
- **Como capturar:**

```ruby
rescue CnpjVal::CnpjValidatorException
  # toda falha de domínio deste pacote
```

#### `CnpjVal::CnpjValidatorTypeError`

- **Herança:** `CnpjVal::CnpjValidatorTypeError < BrUtilsCommons::CnpjUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — ancestral para violações de contrato de tipo.
- **Quando é lançado:** Não é lançado diretamente; prefira lançar uma subclasse folha.
- **Exemplo:** Prefira as subclasses folha de `CnpjVal::CnpjValidatorTypeError` em vez de lançar `CnpjVal::CnpjValidatorTypeError` diretamente.
- **Como capturar:**

```ruby
rescue CnpjVal::CnpjValidatorTypeError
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

#### `CnpjVal::CnpjValidatorInputTypeError`

- **Herança:** `CnpjVal::CnpjValidatorInputTypeError < CnpjVal::CnpjValidatorTypeError < BrUtilsCommons::CnpjUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — o chamador passou um valor de tipo incorreto.
- **Quando é lançado:** Lançado quando a entrada CNPJ não é uma `String` ou um `Array` de strings.
- **Exemplo:**

```ruby
CnpjVal.cnpj_val(12_345)   # raises CnpjVal::CnpjValidatorInputTypeError
```

- **Como capturar:**

```ruby
rescue CnpjVal::CnpjValidatorInputTypeError
  # exatamente este modo de falha

rescue CnpjVal::CnpjValidatorTypeError
  # ancestral mais amplo que cobre esta família
```

#### `CnpjVal::CnpjValidatorInvalidArgumentCombinationException`

- **Herança:** `CnpjVal::CnpjValidatorInvalidArgumentCombinationException < BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — o chamador misturou padrões de argumentos mutuamente exclusivos.
- **Quando é lançado:** Lançado quando os pontos de entrada do validador recebem tanto uma instância/Hash de opções quanto qualquer argumento nomeado não `nil`.
- **Exemplo:**

```ruby
CnpjVal.cnpj_val('91415732000793', { type: 'numeric' }, case_sensitive: false)   # raises CnpjVal::CnpjValidatorInvalidArgumentCombinationException
```

- **Como capturar:**

```ruby
rescue CnpjVal::CnpjValidatorInvalidArgumentCombinationException
  # exatamente este modo de falha

rescue BrUtilsCommons::BrUtilsArgumentError
  # ancestral mais amplo que cobre esta família
```

#### `CnpjVal::CnpjValidatorOptionsTypeError`

- **Herança:** `CnpjVal::CnpjValidatorOptionsTypeError < CnpjVal::CnpjValidatorTypeError < BrUtilsCommons::CnpjUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — o chamador passou um valor de tipo incorreto.
- **Quando é lançado:** Lançado quando uma opção do validador de CNPJ tem um tipo inválido.
- **Exemplo:**

```ruby
CnpjVal.cnpj_val('91415732000793', type: 123)   # raises CnpjVal::CnpjValidatorOptionsTypeError
```

- **Como capturar:**

```ruby
rescue CnpjVal::CnpjValidatorOptionsTypeError
  # exatamente este modo de falha

rescue CnpjVal::CnpjValidatorTypeError
  # ancestral mais amplo que cobre esta família
```

#### `CnpjVal::CnpjValidatorOptionTypeInvalidException`

- **Herança:** `CnpjVal::CnpjValidatorOptionTypeInvalidException < CnpjVal::CnpjValidatorException < BrUtilsCommons::CnpjUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Erro de domínio — um valor de opção não é um dos valores enumerados permitidos.
- **Quando é lançado:** Lançado quando `type` não é um dos valores permitidos (`alphanumeric`, `numeric`).
- **Exemplo:**

```ruby
CnpjVal.cnpj_val('91415732000793', type: 'invalid')   # raises CnpjVal::CnpjValidatorOptionTypeInvalidException
```

- **Como capturar:**

```ruby
rescue CnpjVal::CnpjValidatorOptionTypeInvalidException
  # exatamente este modo de falha

rescue CnpjVal::CnpjValidatorException
  # ancestral mais amplo que cobre esta família
```

#### Granularidade de captura

Cada nível é mostrado como um exemplo independente (não os combine em uma única escada de `rescue` — um tratamento nativo amplo tornaria cláusulas mais estreitas inalcançáveis).

```ruby
require 'cnpj-val'

# 1) Classe nativa — captura erros de uso incorreto desse tipo, inclusive erros de fora da biblioteca.
begin
  CnpjVal.cnpj_val(12_345)
rescue TypeError
  # `CnpjVal::CnpjValidatorInputTypeError`, `CnpjVal::CnpjValidatorOptionsTypeError` e qualquer outro TypeError (da biblioteca ou não)
end
```

```ruby
require 'cnpj-val'

# 1) Classe nativa — captura erros de uso incorreto desse tipo, inclusive erros de fora da biblioteca.
begin
  CnpjVal.cnpj_val('91415732000793', { type: 'numeric' }, case_sensitive: false)
rescue ArgumentError
  # `CnpjVal::CnpjValidatorInvalidArgumentCombinationException` e qualquer outro ArgumentError (da biblioteca ou não)
end
```

```ruby
require 'cnpj-val'

# 1) Classe nativa — captura erros de domínio desse tipo, inclusive erros de fora da biblioteca.
begin
  CnpjVal.cnpj_val('91415732000793', type: 'invalid')
rescue RangeError
  # `CnpjVal::CnpjValidatorOptionTypeInvalidException` e qualquer outro RangeError (da biblioteca ou não)
end
```

```ruby
require 'cnpj-val'

# 2) Ancestral de domínio do pacote — captura todas as violações de regra de negócio deste pacote.
begin
  CnpjVal.cnpj_val('91415732000793', type: 'invalid')
rescue CnpjVal::CnpjValidatorException
  # `CnpjVal::CnpjValidatorOptionTypeInvalidException`, e outras folhas de domínio deste pacote
end
```

```ruby
require 'cnpj-val'

# 3) BrUtilsCommons::Error — captura tudo que qualquer pacote BR Utils lança, independente da ancestralidade nativa.
begin
  CnpjVal.cnpj_val(12_345)
rescue BrUtilsCommons::Error
  # todo erro customizado que inclui BrUtilsCommons::Error
end
```

```ruby
require 'cnpj-val'

# 4) Classe folha específica — captura apenas aquele modo de falha exato.
begin
  CnpjVal.cnpj_val(12_345)
rescue CnpjVal::CnpjValidatorInputTypeError
  # apenas CnpjVal::CnpjValidatorInputTypeError
end
```

#### Atributos notáveis

Atributos estruturados em erros lançados ou construídos:

- `CnpjVal::CnpjValidatorInputTypeError`: `actual_input`, `actual_type`, `expected_type`
- `CnpjVal::CnpjValidatorOptionTypeInvalidException`: `actual_input`, `expected_values`
- `CnpjVal::CnpjValidatorOptionsTypeError`: `option_name`, `actual_input`, `actual_type`, `expected_type`

## API

### Exportações

Após `require 'cnpj-val'`:

- **`CnpjVal.cnpj_val`**: `(cnpj_input, options = nil, **keywords) -> Boolean` — helper de conveniência.
- **`CnpjVal::CnpjValidator`**: Classe para validar CNPJ com opções padrão opcionais; aceita `String` ou `Array<String>` em `is_valid`.
- **`CnpjVal::CnpjValidatorOptions`**: Classe que armazena opções; suporta mesclagem via construtor, `set` e argumentos nomeados.
- **`CnpjVal::CNPJ_LENGTH`**: `14` (constante).
- **`CnpjVal::VERSION`**: string de versão da gem.
- **Predicado de tipo**: `CnpjVal::CnpjInput` — `CnpjVal::CnpjInput.accept?(value)` / `CnpjVal::CnpjInput === value` é verdadeiro apenas para `String` ou `Array<String>`.
- **Marcadores de tipo**: `CnpjVal::CnpjType`, `CnpjVal::CnpjValidatorOptionsInput`.
- **Erros**: `BrUtilsCommons::Error`, `CnpjVal::CnpjValidatorException`, `CnpjVal::CnpjValidatorInvalidArgumentCombinationException`, `CnpjVal::CnpjValidatorInputTypeError`/`CnpjVal::CnpjValidatorOptionsTypeError`, `CnpjVal::CnpjValidatorOptionTypeInvalidException`.

### Outros recursos disponíveis

- **`CnpjVal::CnpjValidatorOptions::CNPJ_LENGTH`**: `14`.
- **`CnpjVal::CnpjValidatorOptions::DEFAULT_CASE_SENSITIVE`**: `true`.
- **`CnpjVal::CnpjValidatorOptions::DEFAULT_TYPE`**: `'alphanumeric'`.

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
