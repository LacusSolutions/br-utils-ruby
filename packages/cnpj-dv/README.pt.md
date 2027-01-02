![cnpj-dv para Ruby](https://br-utils.vercel.app/img/cover_cnpj-dv.jpg)

> 🚀 **Suporte total ao [novo formato alfanumérico de CNPJ](https://github.com/user-attachments/files/23937961/calculodvcnpjalfanaumerico.pdf).**

> 🌎 [Access documentation in English](https://github.com/LacusSolutions/br-utils-ruby/blob/main/packages/cnpj-dv/README.md)

Utilitário em Ruby para calcular os dígitos verificadores de CNPJ (Cadastro Nacional da Pessoa Jurídica).

## Recursos

- ✅ **CNPJ alfanumérico**: Suporte completo ao novo formato alfanumérico de CNPJ (a partir de 2026)
- ✅ **Entrada flexível**: Aceita `String` ou `Array` de strings
- ✅ **Agnóstico ao formato**: Remove caracteres não alfanuméricos da entrada em string e converte letras para maiúsculas
- ✅ **Junção em array**: Strings com vários caracteres em arrays são concatenadas e interpretadas como uma única sequência
- ✅ **Validação de entrada**: Rejeita CNPJs inelegíveis (base toda zero `00000000`, filial `0000`, ou 12 dígitos numéricos repetidos)
- ✅ **Avaliação lazy**: Dígitos verificadores são calculados apenas quando acessados (via métodos)
- ✅ **Cache**: Valores calculados são armazenados em cache para acessos subsequentes
- ✅ **Dependências mínimas**: Apenas [`br-utils-commons`](https://rubygems.org/gems/br-utils-commons)
- ✅ **Tratamento de erros**: Erros de uso da API vs erros de domínio, com o marcador `BrUtilsCommons::Error` para resgate em nível de biblioteca

## Instalação

Instale a gem diretamente:

```bash
gem install cnpj-dv
```

Ou adicione ao seu `Gemfile` e execute `bundle install`:

```ruby
gem 'cnpj-dv'
```

## Require

```ruby
require 'cnpj-dv'
```

## Início rápido

```ruby
require 'cnpj-dv'

check_digits = CnpjDV::CnpjCheckDigits.new('914157320007')

check_digits.first    # => '9'
check_digits.second   # => '3'
check_digits.both     # => '93'
check_digits.cnpj     # => '91415732000793'
```

Com CNPJ alfanumérico (novo formato):

```ruby
require 'cnpj-dv'

check_digits = CnpjDV::CnpjCheckDigits.new('MGKGMJ9X0001')

check_digits.first    # => '6'
check_digits.second   # => '8'
check_digits.both     # => '68'
check_digits.cnpj     # => 'MGKGMJ9X000168'
```

## Utilização

O principal recurso deste pacote é a classe `CnpjDV::CnpjCheckDigits`. Por meio da instância, você acessa as informações dos dígitos verificadores do CNPJ:

- **`initialize`**: `CnpjDV::CnpjCheckDigits.new(cnpj_input)` — `cnpj_input` deve ser `String` ou `Array` de strings. Após a sanitização, o valor deve ter 12–14 caracteres alfanuméricos (formatação removida em strings; letras em maiúsculas). Apenas os **primeiros 12** caracteres entram como base; com 13 ou 14 caracteres (ex.: CNPJ completo com DV anteriores), os caracteres 13 e 14 são **ignorados** e os dígitos são recalculados. Não há **opções**, argumentos nomeados nem objeto de configuração — o construtor recebe apenas a entrada de CNPJ.
- **`first`**: Primeiro dígito verificador (13º caractere do CNPJ completo). Lazy, em cache.
- **`second`**: Segundo dígito verificador (14º caractere do CNPJ completo). Lazy, em cache.
- **`both`**: Ambos os dígitos verificadores concatenados em uma string.
- **`cnpj`**: O CNPJ completo como string de 14 caracteres (12 da base + 2 dígitos verificadores).

### Formatos de entrada

A classe `CnpjCheckDigits` aceita múltiplos formatos de entrada:

**String:** dígitos e/ou letras crus, ou CNPJ formatado (ex.: `91.415.732/0007-93`, `MG.KGM.J9X/0001-68`). Caracteres não alfanuméricos são removidos; letras minúsculas viram maiúsculas.

**Array de strings:** cada elemento deve ser string; os valores são concatenados e interpretados como uma única string (ex.: `['9','1','4',…]`, `['9141','5732','0007']`, `['MG','KGM','J9X','0001']`). Elementos que não são strings não são permitidos.

```ruby
require 'cnpj-dv'

# String — crua, formatada ou com DV existentes (apenas os 12 primeiros caracteres são usados)
CnpjDV::CnpjCheckDigits.new('914157320007')
CnpjDV::CnpjCheckDigits.new('91.415.732/0007')
CnpjDV::CnpjCheckDigits.new('91415732000793')

# Array de strings — elementos de um ou vários caracteres
CnpjDV::CnpjCheckDigits.new(%w[9 1 4 1 5 7 3 2 0 0 0 7])
CnpjDV::CnpjCheckDigits.new(%w[9141 5732 0007])
CnpjDV::CnpjCheckDigits.new(%w[MG KGM J9X 0001])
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
| `CnpjDV::CnpjCheckDigitsInputTypeError` | `CnpjDV::CnpjCheckDigitsTypeError < TypeError` (+ `include BrUtilsCommons::Error`) | Uso incorreto da API | Lançado quando a entrada CNPJ não é uma `String` ou um `Array` de strings. |
| `CnpjDV::CnpjCheckDigitsInputInvalidException` | `CnpjDV::CnpjCheckDigitsException < RangeError` (+ `include BrUtilsCommons::Error`) | Erro de domínio | Lançado quando o base ID é `00000000`, o branch ID é `0000` ou os primeiros 12 caracteres são o mesmo dígito numérico. |
| `CnpjDV::CnpjCheckDigitsInputLengthException` | `CnpjDV::CnpjCheckDigitsException < RangeError` (+ `include BrUtilsCommons::Error`) | Erro de domínio | Lançado quando a entrada CNPJ saneada não contém de 12 a 14 caracteres alfanuméricos. |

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

#### `CnpjDV::CnpjCheckDigitsException`

- **Herança:** `CnpjDV::CnpjCheckDigitsException < BrUtilsCommons::CnpjUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Erro de domínio — ancestral para todas as falhas de domínio de `cnpj-dv`.
- **Quando é lançado:** Não é lançado diretamente; prefira lançar ou construir uma subclasse folha.
- **Exemplo:** Prefira uma subclasse folha concreta em vez de lançar `CnpjDV::CnpjCheckDigitsException` diretamente.
- **Como capturar:**

```ruby
rescue CnpjDV::CnpjCheckDigitsException
  # toda falha de domínio deste pacote
```

#### `CnpjDV::CnpjCheckDigitsTypeError`

- **Herança:** `CnpjDV::CnpjCheckDigitsTypeError < BrUtilsCommons::CnpjUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — ancestral para violações de contrato de tipo.
- **Quando é lançado:** Não é lançado diretamente; prefira lançar uma subclasse folha.
- **Exemplo:** Prefira as subclasses folha de `CnpjDV::CnpjCheckDigitsTypeError` em vez de lançar `CnpjDV::CnpjCheckDigitsTypeError` diretamente.
- **Como capturar:**

```ruby
rescue CnpjDV::CnpjCheckDigitsTypeError
  # toda violação de contrato de tipo deste pacote
```

#### `CnpjDV::CnpjCheckDigitsInputTypeError`

- **Herança:** `CnpjDV::CnpjCheckDigitsInputTypeError < CnpjDV::CnpjCheckDigitsTypeError < BrUtilsCommons::CnpjUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — o chamador passou um valor de tipo incorreto.
- **Quando é lançado:** Lançado quando a entrada CNPJ não é uma `String` ou um `Array` de strings.
- **Exemplo:**

```ruby
CnpjDV::CnpjCheckDigits.new(12_345_678_000_100)   # raises CnpjDV::CnpjCheckDigitsInputTypeError
```

- **Como capturar:**

```ruby
rescue CnpjDV::CnpjCheckDigitsInputTypeError
  # exatamente este modo de falha

rescue CnpjDV::CnpjCheckDigitsTypeError
  # ancestral mais amplo que cobre esta família
```

#### `CnpjDV::CnpjCheckDigitsInputInvalidException`

- **Herança:** `CnpjDV::CnpjCheckDigitsInputInvalidException < CnpjDV::CnpjCheckDigitsException < BrUtilsCommons::CnpjUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Erro de domínio — um valor viola uma regra de domínio que não é de faixa numérica nem de comprimento.
- **Quando é lançado:** Lançado quando o base ID é `00000000`, o branch ID é `0000` ou os primeiros 12 caracteres são o mesmo dígito numérico.
- **Exemplo:**

```ruby
CnpjDV::CnpjCheckDigits.new('000000000001')   # raises CnpjDV::CnpjCheckDigitsInputInvalidException
```

- **Como capturar:**

```ruby
rescue CnpjDV::CnpjCheckDigitsInputInvalidException
  # exatamente este modo de falha

rescue CnpjDV::CnpjCheckDigitsException
  # ancestral mais amplo que cobre esta família
```

#### `CnpjDV::CnpjCheckDigitsInputLengthException`

- **Herança:** `CnpjDV::CnpjCheckDigitsInputLengthException < CnpjDV::CnpjCheckDigitsException < BrUtilsCommons::CnpjUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Erro de domínio — o comprimento de uma string ou coleção viola uma regra de negócio.
- **Quando é lançado:** Lançado quando a entrada CNPJ saneada não contém de 12 a 14 caracteres alfanuméricos.
- **Exemplo:**

```ruby
CnpjDV::CnpjCheckDigits.new('12345678901')   # raises CnpjDV::CnpjCheckDigitsInputLengthException
```

- **Como capturar:**

```ruby
rescue CnpjDV::CnpjCheckDigitsInputLengthException
  # exatamente este modo de falha

rescue CnpjDV::CnpjCheckDigitsException
  # ancestral mais amplo que cobre esta família
```

#### Granularidade de captura

Cada nível é mostrado como um exemplo independente (não os combine em uma única escada de `rescue` — um tratamento nativo amplo tornaria cláusulas mais estreitas inalcançáveis).

```ruby
require 'cnpj-dv'

# 1) Classe nativa — captura erros de uso incorreto desse tipo, inclusive erros de fora da biblioteca.
begin
  CnpjDV::CnpjCheckDigits.new(12_345_678_000_100)
rescue TypeError
  # `CnpjDV::CnpjCheckDigitsInputTypeError` e qualquer outro TypeError (da biblioteca ou não)
end
```

```ruby
require 'cnpj-dv'

# 1) Classe nativa — captura erros de domínio desse tipo, inclusive erros de fora da biblioteca.
begin
  CnpjDV::CnpjCheckDigits.new('000000000001')
rescue RangeError
  # `CnpjDV::CnpjCheckDigitsInputInvalidException`, `CnpjDV::CnpjCheckDigitsInputLengthException` e qualquer outro RangeError (da biblioteca ou não)
end
```

```ruby
require 'cnpj-dv'

# 2) Ancestral de domínio do pacote — captura todas as violações de regra de negócio deste pacote.
begin
  CnpjDV::CnpjCheckDigits.new('000000000001')
rescue CnpjDV::CnpjCheckDigitsException
  # `CnpjDV::CnpjCheckDigitsInputInvalidException`, `CnpjDV::CnpjCheckDigitsInputLengthException`, e outras folhas de domínio deste pacote
end
```

```ruby
require 'cnpj-dv'

# 3) BrUtilsCommons::Error — captura tudo que qualquer pacote BR Utils lança, independente da ancestralidade nativa.
begin
  CnpjDV::CnpjCheckDigits.new(12_345_678_000_100)
rescue BrUtilsCommons::Error
  # todo erro customizado que inclui BrUtilsCommons::Error
end
```

```ruby
require 'cnpj-dv'

# 4) Classe folha específica — captura apenas aquele modo de falha exato.
begin
  CnpjDV::CnpjCheckDigits.new(12_345_678_000_100)
rescue CnpjDV::CnpjCheckDigitsInputTypeError
  # apenas CnpjDV::CnpjCheckDigitsInputTypeError
end
```

#### Atributos notáveis

Atributos estruturados em erros lançados ou construídos:

- `CnpjDV::CnpjCheckDigitsInputInvalidException`: `actual_input`, `reason`
- `CnpjDV::CnpjCheckDigitsInputLengthException`: `actual_input`, `evaluated_input`, `min_expected_length`, `max_expected_length`
- `CnpjDV::CnpjCheckDigitsInputTypeError`: `actual_input`, `actual_type`, `expected_type`

### Outros recursos disponíveis

Após `require 'cnpj-dv'`:

- **`CnpjDV::CNPJ_MIN_LENGTH`**: `12`
- **`CnpjDV::CNPJ_MAX_LENGTH`**: `14`
- **Erros**: veja acima (`BrUtilsCommons::Error`, `CnpjDV::CnpjCheckDigitsException` e folhas levantadas)

## Algoritmo de cálculo

O pacote calcula os dígitos verificadores com as regras oficiais brasileiras de módulo 11 estendidas a caracteres alfanuméricos:

1. **Valor do caractere:** cada caractere contribui com `ord(caractere) − 48` (assim `0`–`9` permanecem 0–9; letras usam o deslocamento ASCII em relação a `0`).
2. **Pesos:** da **direita para a esquerda**, multiplicar pelos pesos que ciclam **2, 3, 4, 5, 6, 7, 8, 9** e voltam a 2.
3. **Primeiro dígito verificador (13ª posição):** aplicar os itens 1–2 aos **primeiros 12** caracteres da base; seja `r = soma % 11`. O dígito é `0` se `r < 2`, senão `11 − r`.
4. **Segundo dígito verificador (14ª posição):** aplicar os itens 1–2 aos 12 primeiros caracteres **mais** o primeiro dígito verificador; mesma fórmula para `r`.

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
