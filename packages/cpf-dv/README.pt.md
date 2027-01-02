![cpf-dv para Ruby](https://br-utils.vercel.app/img/cover_cpf-dv.jpg)

> 🌎 [Access documentation in English](https://github.com/LacusSolutions/br-utils-ruby/blob/main/packages/cpf-dv/README.md)

Utilitário em Ruby para calcular os dígitos verificadores de CPF (Cadastro de Pessoa Física).

## Recursos

- ✅ **Entrada flexível**: Aceita `String` ou `Array` de strings
- ✅ **Agnóstico ao formato**: Remove caracteres não numéricos da entrada em string
- ✅ **Junção em array**: Strings com vários caracteres em arrays são concatenadas e interpretadas como uma única sequência
- ✅ **Validação de entrada**: Rejeita CPFs inelegíveis (9 dígitos idênticos na base — padrão de repetição)
- ✅ **Avaliação lazy**: Dígitos verificadores são calculados apenas quando acessados (via métodos)
- ✅ **Cache**: Valores calculados são armazenados em cache para acessos subsequentes
- ✅ **Dependências mínimas**: Apenas [`br-utils-commons`](https://rubygems.org/gems/br-utils-commons)
- ✅ **Tratamento de erros**: Erros de uso da API vs erros de domínio, com o marcador `BrUtilsCommons::Error` para resgate em nível de biblioteca

## Instalação

Instale a gem diretamente:

```bash
gem install cpf-dv
```

Ou adicione ao seu `Gemfile` e execute `bundle install`:

```ruby
gem 'cpf-dv'
```

## Require

```ruby
require 'cpf-dv'
```

## Início rápido

```ruby
require 'cpf-dv'

check_digits = CpfDV::CpfCheckDigits.new('054496519')

check_digits.first    # => '1'
check_digits.second   # => '0'
check_digits.both     # => '10'
check_digits.cpf      # => '05449651910'
```

## Utilização

O principal recurso deste pacote é a classe `CpfDV::CpfCheckDigits`. Por meio da instância, você acessa as informações dos dígitos verificadores do CPF:

- **`initialize`**: `CpfDV::CpfCheckDigits.new(cpf_input)` — `cpf_input` deve ser `String` ou `Array` de strings. Após a sanitização, o valor deve ter 9–11 dígitos (formatação removida em strings). Apenas os **primeiros 9** dígitos entram como base; com 10 ou 11 dígitos (ex.: CPF completo com DV anteriores), os dígitos 10 e 11 são **ignorados** e os dígitos verificadores são recalculados. Não há **opções**, argumentos nomeados nem objeto de configuração — o construtor recebe apenas a entrada de CPF.
- **`first`**: Primeiro dígito verificador (10º dígito do CPF completo). Lazy, em cache.
- **`second`**: Segundo dígito verificador (11º dígito do CPF completo). Lazy, em cache.
- **`both`**: Ambos os dígitos verificadores concatenados em uma string.
- **`cpf`**: O CPF completo como string de 11 dígitos (9 da base + 2 dígitos verificadores).

### Formatos de entrada

A classe `CpfCheckDigits` aceita múltiplos formatos de entrada:

**String:** dígitos crus ou CPF formatado (ex.: `054.496.519-10`, `123.456.789`). Caracteres não numéricos são removidos. Zeros à esquerda são preservados.

**Array de strings:** cada elemento deve ser string; os valores são concatenados e interpretados como uma única string (ex.: `['0','5','4',…]`, `['054','496','519']`, `['054496519']`). Elementos que não são strings não são permitidos.

```ruby
require 'cpf-dv'

# String — crua, formatada ou com DV existentes (apenas os 9 primeiros dígitos são usados)
CpfDV::CpfCheckDigits.new('054496519')
CpfDV::CpfCheckDigits.new('054.496.519-10')
CpfDV::CpfCheckDigits.new('05449651910')

# Array de strings — elementos de um ou vários caracteres
CpfDV::CpfCheckDigits.new(%w[0 5 4 4 9 6 5 1 9])
CpfDV::CpfCheckDigits.new(%w[054 496 519])
CpfDV::CpfCheckDigits.new(%w[054496519])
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
| `CpfDV::CpfCheckDigitsInputTypeError` | `CpfDV::CpfCheckDigitsTypeError < TypeError` (+ `include BrUtilsCommons::Error`) | Uso incorreto da API | Lançado quando a entrada CPF não é uma `String` ou um `Array` de strings. |
| `CpfDV::CpfCheckDigitsInputInvalidException` | `CpfDV::CpfCheckDigitsException < RangeError` (+ `include BrUtilsCommons::Error`) | Erro de domínio | Lançado quando os 9 primeiros dígitos são todos o mesmo dígito. |
| `CpfDV::CpfCheckDigitsInputLengthException` | `CpfDV::CpfCheckDigitsException < RangeError` (+ `include BrUtilsCommons::Error`) | Erro de domínio | Lançado quando a entrada CPF saneada não contém de 9 a 11 dígitos. |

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

#### `CpfDV::CpfCheckDigitsException`

- **Herança:** `CpfDV::CpfCheckDigitsException < BrUtilsCommons::CpfUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Erro de domínio — ancestral para todas as falhas de domínio de `cpf-dv`.
- **Quando é lançado:** Não é lançado diretamente; prefira lançar ou construir uma subclasse folha.
- **Exemplo:** Prefira uma subclasse folha concreta em vez de lançar `CpfDV::CpfCheckDigitsException` diretamente.
- **Como capturar:**

```ruby
rescue CpfDV::CpfCheckDigitsException
  # toda falha de domínio deste pacote
```

#### `CpfDV::CpfCheckDigitsTypeError`

- **Herança:** `CpfDV::CpfCheckDigitsTypeError < BrUtilsCommons::CpfUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — ancestral para violações de contrato de tipo.
- **Quando é lançado:** Não é lançado diretamente; prefira lançar uma subclasse folha.
- **Exemplo:** Prefira as subclasses folha de `CpfDV::CpfCheckDigitsTypeError` em vez de lançar `CpfDV::CpfCheckDigitsTypeError` diretamente.
- **Como capturar:**

```ruby
rescue CpfDV::CpfCheckDigitsTypeError
  # toda violação de contrato de tipo deste pacote
```

#### `CpfDV::CpfCheckDigitsInputTypeError`

- **Herança:** `CpfDV::CpfCheckDigitsInputTypeError < CpfDV::CpfCheckDigitsTypeError < BrUtilsCommons::CpfUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — o chamador passou um valor de tipo incorreto.
- **Quando é lançado:** Lançado quando a entrada CPF não é uma `String` ou um `Array` de strings.
- **Exemplo:**

```ruby
CpfDV::CpfCheckDigits.new(123_456_789)   # raises CpfDV::CpfCheckDigitsInputTypeError
```

- **Como capturar:**

```ruby
rescue CpfDV::CpfCheckDigitsInputTypeError
  # exatamente este modo de falha

rescue CpfDV::CpfCheckDigitsTypeError
  # ancestral mais amplo que cobre esta família
```

#### `CpfDV::CpfCheckDigitsInputInvalidException`

- **Herança:** `CpfDV::CpfCheckDigitsInputInvalidException < CpfDV::CpfCheckDigitsException < BrUtilsCommons::CpfUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Erro de domínio — um valor viola uma regra de domínio que não é de faixa numérica nem de comprimento.
- **Quando é lançado:** Lançado quando os 9 primeiros dígitos são todos o mesmo dígito.
- **Exemplo:**

```ruby
CpfDV::CpfCheckDigits.new('111111111')   # raises CpfDV::CpfCheckDigitsInputInvalidException
```

- **Como capturar:**

```ruby
rescue CpfDV::CpfCheckDigitsInputInvalidException
  # exatamente este modo de falha

rescue CpfDV::CpfCheckDigitsException
  # ancestral mais amplo que cobre esta família
```

#### `CpfDV::CpfCheckDigitsInputLengthException`

- **Herança:** `CpfDV::CpfCheckDigitsInputLengthException < CpfDV::CpfCheckDigitsException < BrUtilsCommons::CpfUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Erro de domínio — o comprimento de uma string ou coleção viola uma regra de negócio.
- **Quando é lançado:** Lançado quando a entrada CPF saneada não contém de 9 a 11 dígitos.
- **Exemplo:**

```ruby
CpfDV::CpfCheckDigits.new('1234567890')   # raises CpfDV::CpfCheckDigitsInputLengthException
```

- **Como capturar:**

```ruby
rescue CpfDV::CpfCheckDigitsInputLengthException
  # exatamente este modo de falha

rescue CpfDV::CpfCheckDigitsException
  # ancestral mais amplo que cobre esta família
```

#### Granularidade de captura

Cada nível é mostrado como um exemplo independente (não os combine em uma única escada de `rescue` — um tratamento nativo amplo tornaria cláusulas mais estreitas inalcançáveis).

```ruby
require 'cpf-dv'

# 1) Classe nativa — captura erros de uso incorreto desse tipo, inclusive erros de fora da biblioteca.
begin
  CpfDV::CpfCheckDigits.new(123_456_789)
rescue TypeError
  # `CpfDV::CpfCheckDigitsInputTypeError` e qualquer outro TypeError (da biblioteca ou não)
end
```

```ruby
require 'cpf-dv'

# 1) Classe nativa — captura erros de domínio desse tipo, inclusive erros de fora da biblioteca.
begin
  CpfDV::CpfCheckDigits.new('111111111')
rescue RangeError
  # `CpfDV::CpfCheckDigitsInputInvalidException`, `CpfDV::CpfCheckDigitsInputLengthException` e qualquer outro RangeError (da biblioteca ou não)
end
```

```ruby
require 'cpf-dv'

# 2) Ancestral de domínio do pacote — captura todas as violações de regra de negócio deste pacote.
begin
  CpfDV::CpfCheckDigits.new('111111111')
rescue CpfDV::CpfCheckDigitsException
  # `CpfDV::CpfCheckDigitsInputInvalidException`, `CpfDV::CpfCheckDigitsInputLengthException`, e outras folhas de domínio deste pacote
end
```

```ruby
require 'cpf-dv'

# 3) BrUtilsCommons::Error — captura tudo que qualquer pacote BR Utils lança, independente da ancestralidade nativa.
begin
  CpfDV::CpfCheckDigits.new(123_456_789)
rescue BrUtilsCommons::Error
  # todo erro customizado que inclui BrUtilsCommons::Error
end
```

```ruby
require 'cpf-dv'

# 4) Classe folha específica — captura apenas aquele modo de falha exato.
begin
  CpfDV::CpfCheckDigits.new(123_456_789)
rescue CpfDV::CpfCheckDigitsInputTypeError
  # apenas CpfDV::CpfCheckDigitsInputTypeError
end
```

#### Atributos notáveis

Atributos estruturados em erros lançados ou construídos:

- `CpfDV::CpfCheckDigitsInputInvalidException`: `actual_input`, `reason`
- `CpfDV::CpfCheckDigitsInputLengthException`: `actual_input`, `evaluated_input`, `min_expected_length`, `max_expected_length`
- `CpfDV::CpfCheckDigitsInputTypeError`: `actual_input`, `actual_type`, `expected_type`

### Outros recursos disponíveis

Após `require 'cpf-dv'`:

- **`CpfDV::CPF_MIN_LENGTH`**: `9`
- **`CpfDV::CPF_MAX_LENGTH`**: `11`
- **Erros**: veja acima (`BrUtilsCommons::Error`, `CpfDV::CpfCheckDigitsException` e folhas levantadas)

## Algoritmo de cálculo

O pacote calcula os dígitos verificadores do CPF usando o algoritmo oficial brasileiro de módulo 11:

1. **Primeiro dígito verificador (10ª posição):** aplicar aos **primeiros 9** dígitos da base; pesos **10, 9, 8, 7, 6, 5, 4, 3, 2** (da esquerda para a direita); seja `resto = 11 - (soma(dígito × peso) % 11)`. O dígito é `0` se `resto > 9`, senão `resto`.
2. **Segundo dígito verificador (11ª posição):** aplicar aos 9 dígitos da base **mais** o primeiro dígito verificador; pesos **11, 10, 9, 8, 7, 6, 5, 4, 3, 2** (da esquerda para a direita); mesma fórmula para `resto`.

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
