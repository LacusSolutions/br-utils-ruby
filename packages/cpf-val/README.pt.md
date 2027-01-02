![cpf-val para Ruby](https://br-utils.vercel.app/img/cover_cpf-val.jpg)

> 🌎 [Access documentation in English](./README.md)

Utilitário em Ruby para validar CPF (Cadastro de Pessoa Física).

## Recursos

- ✅ **CPF de 11 dígitos**: Valida o CPF brasileiro padrão de 11 dígitos pelo algoritmo oficial de módulo 11
- ✅ **Entrada flexível**: Aceita `String` ou `Array` de strings; elementos do array são concatenados na ordem
- ✅ **Agnóstico ao formato**: Remove todos os caracteres não numéricos antes de validar
- ✅ **Rejeição de dígitos repetidos**: Bases com todos os dígitos iguais (ex.: `111.111.111-11`, `00000000000`) são rejeitadas
- ✅ **Tratamento de erros**: Erros tipados de uso incorreto da API, com marcador `BrUtilsCommons::Error` para rescue em toda a biblioteca
- ✅ **Dependências mínimas**: [`cpf-dv`](https://rubygems.org/gems/cpf-dv) para cálculo dos dígitos verificadores e [`br-utils-commons`](https://rubygems.org/gems/br-utils-commons) para descrição de tipos nas mensagens de erro
- ✅ **API dupla**: Orientada a objetos (`CpfVal::CpfValidator`) e funcional (`CpfVal.cpf_val`)

## Instalação

Instale a gem diretamente:

```bash
gem install cpf-val
```

Ou adicione ao seu `Gemfile` e execute `bundle install`:

```ruby
gem 'cpf-val'
```

## Require

```ruby
require 'cpf-val'
```

## Início rápido

```ruby
require 'cpf-val'

validator = CpfVal::CpfValidator.new

validator.is_valid('12345678909')      # => true
validator.is_valid('123.456.789-09')   # => true
validator.is_valid('12345678910')      # => false (dígitos verificadores inválidos)
validator.is_valid('00000000000')      # => false (dígitos repetidos)
```

Helper funcional:

```ruby
require 'cpf-val'

CpfVal.cpf_val('12345678909')      # => true
CpfVal.cpf_val('123.456.789-09')   # => true
CpfVal.cpf_val('12345678910')      # => false
```

## Utilização

Os pontos principais são a classe `CpfVal::CpfValidator` e o helper `CpfVal.cpf_val`.

### `CpfVal::CpfValidator`

- **`initialize`**: Não recebe argumentos. A validação de CPF não possui opções de configuração.
- **`is_valid(cpf_input)`**: Valida um valor CPF.

  A entrada é normalizada para string (arrays de strings são concatenados). Em seguida, todos os caracteres não numéricos são removidos. Se o comprimento após sanitização não for exatamente **11**, se a base for uma sequência de dígitos todos iguais ou se os dígitos verificadores não coincidirem (`CpfDV::CpfCheckDigits` de **`cpf-dv`**), o método retorna `false` — nenhuma exceção é lançada por falha de validação.

  Se a entrada não for `String` nem `Array` de strings, é lançada **`CpfVal::CpfValidatorInputTypeError`**.

```ruby
require 'cpf-val'

validator = CpfVal::CpfValidator.new

validator.is_valid('123.456.789-09')              # => true
validator.is_valid('12345678909')                 # => true
validator.is_valid(['123', '456', '789', '09'])   # => true
validator.is_valid('12345678910')                 # => false (dígitos verificadores inválidos)
validator.is_valid('11111111111')                 # => false (dígitos repetidos)
```

### Helper funcional

`CpfVal.cpf_val` instancia um novo `CpfVal::CpfValidator` e chama `is_valid(cpf_input)` uma vez. Recebe apenas o valor de entrada:

```ruby
require 'cpf-val'

CpfVal.cpf_val('11144477735')      # => true
CpfVal.cpf_val('111.444.777-35')   # => true
CpfVal.cpf_val('11144477736')      # => false
```

### Formatos de entrada

**String:** Apenas dígitos ou CPF já formatado (ex.: `123.456.789-09`, `499.784.420-90`, `011_258_960_00`). Caracteres não numéricos são removidos antes da validação; o resultado deve ter exatamente 11 dígitos.

**Array de strings:** Cada elemento deve ser `String`; os valores são concatenados (ex.: por dígito, segmentos agrupados ou misturados com pontuação). Elementos que não sejam string lançam **`CpfVal::CpfValidatorInputTypeError`**.

```ruby
require 'cpf-val'

CpfVal.cpf_val(['1', '2', '3', '4', '5', '6', '7', '8', '9', '0', '9'])   # => true
CpfVal.cpf_val(['123.456', '789-09'])   # => true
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
| `CpfVal::CpfValidatorInputTypeError` | `CpfVal::CpfValidatorTypeError < TypeError` (+ `include BrUtilsCommons::Error`) | Uso incorreto da API | Lançado quando a entrada CPF não é uma `String` ou um `Array` de strings. |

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

#### `CpfVal::CpfValidatorException`

- **Herança:** `CpfVal::CpfValidatorException < BrUtilsCommons::CpfUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Erro de domínio — ancestral para todas as falhas de domínio de `cpf-val`.
- **Quando é lançado:** Não é lançado diretamente; prefira lançar ou construir uma subclasse folha.
- **Exemplo:** Prefira uma subclasse folha concreta em vez de lançar `CpfVal::CpfValidatorException` diretamente.
- **Como capturar:**

```ruby
rescue CpfVal::CpfValidatorException
  # toda falha de domínio deste pacote
```

#### `CpfVal::CpfValidatorTypeError`

- **Herança:** `CpfVal::CpfValidatorTypeError < BrUtilsCommons::CpfUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — ancestral para violações de contrato de tipo.
- **Quando é lançado:** Não é lançado diretamente; prefira lançar uma subclasse folha.
- **Exemplo:** Prefira as subclasses folha de `CpfVal::CpfValidatorTypeError` em vez de lançar `CpfVal::CpfValidatorTypeError` diretamente.
- **Como capturar:**

```ruby
rescue CpfVal::CpfValidatorTypeError
  # toda violação de contrato de tipo deste pacote
```

#### `CpfVal::CpfValidatorInputTypeError`

- **Herança:** `CpfVal::CpfValidatorInputTypeError < CpfVal::CpfValidatorTypeError < BrUtilsCommons::CpfUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — o chamador passou um valor de tipo incorreto.
- **Quando é lançado:** Lançado quando a entrada CPF não é uma `String` ou um `Array` de strings.
- **Exemplo:**

```ruby
CpfVal.cpf_val(123)   # raises CpfVal::CpfValidatorInputTypeError
```

- **Como capturar:**

```ruby
rescue CpfVal::CpfValidatorInputTypeError
  # exatamente este modo de falha

rescue CpfVal::CpfValidatorTypeError
  # ancestral mais amplo que cobre esta família
```

#### Granularidade de captura

Cada nível é mostrado como um exemplo independente (não os combine em uma única escada de `rescue` — um tratamento nativo amplo tornaria cláusulas mais estreitas inalcançáveis).

```ruby
require 'cpf-val'

# 1) Classe nativa — captura erros de uso incorreto desse tipo, inclusive erros de fora da biblioteca.
begin
  CpfVal.cpf_val(123)
rescue TypeError
  # `CpfVal::CpfValidatorInputTypeError` e qualquer outro TypeError (da biblioteca ou não)
end
```

```ruby
require 'cpf-val'

# 2) Ancestral de domínio do pacote — este pacote não define folhas de domínio.
# Falhas de domínio de outros pacotes BR Utils são capturadas por
# BrUtilsCommons::BrUtilsException.
begin
  CpfVal.cpf_val(123)
rescue BrUtilsCommons::BrUtilsException
  # falhas de domínio de outros pacotes BR Utils (não lançadas por este pacote)
end
```

```ruby
require 'cpf-val'

# 3) BrUtilsCommons::Error — captura tudo que qualquer pacote BR Utils lança, independente da ancestralidade nativa.
begin
  CpfVal.cpf_val(123)
rescue BrUtilsCommons::Error
  # todo erro customizado que inclui BrUtilsCommons::Error
end
```

```ruby
require 'cpf-val'

# 4) Classe folha específica — captura apenas aquele modo de falha exato.
begin
  CpfVal.cpf_val(123)
rescue CpfVal::CpfValidatorInputTypeError
  # apenas CpfVal::CpfValidatorInputTypeError
end
```

#### Atributos notáveis

Atributos estruturados em erros lançados ou construídos:

- `CpfVal::CpfValidatorInputTypeError`: `actual_input`, `actual_type`, `expected_type`

## API

### Exportações

Após `require 'cpf-val'`:

- **`CpfVal.cpf_val`**: `(cpf_input) -> Boolean` — helper de conveniência.
- **`CpfVal::CpfValidator`**: Classe para validar CPF (sem opções); aceita `String` ou `Array<String>` em `is_valid`.
- **`CpfVal::CPF_LENGTH`**: `11` (constante).
- **`CpfVal::VERSION`**: string de versão da gem.
- **Predicado de tipo**: `CpfVal::CpfInput` — `CpfVal::CpfInput.accept?(value)` / `CpfVal::CpfInput === value` é verdadeiro apenas para `String` ou `Array<String>`.
- **Erros**: `BrUtilsCommons::Error`, `CpfVal::CpfValidatorInputTypeError`.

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
