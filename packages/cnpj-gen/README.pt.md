![cnpj-gen para Ruby](https://br-utils.vercel.app/img/cover_cnpj-gen.jpg)

> 🚀 **Suporte total ao [novo formato alfanumérico de CNPJ](https://github.com/user-attachments/files/23937961/calculodvcnpjalfanaumerico.pdf).**

> 🌎 [Access documentation in English](./README.md)

Utilitário em Ruby para gerar CNPJs válidos (Cadastro Nacional da Pessoa Jurídica).

## Recursos

- ✅ **CNPJ alfanumérico**: Gera CNPJ de 14 caracteres com conjuntos opcionais numérico, alfabético ou alfanumérico (padrão)
- ✅ **Prefixo opcional**: Informe de 0 a 12 caracteres alfanuméricos para fixar o início do CNPJ (ex.: base) e gerar o restante com dígitos verificadores válidos
- ✅ **Formatação**: Opção de retornar a string no formato padrão (`00.000.000/0000-00`)
- ✅ **Gerador reutilizável**: Classe `CnpjGen::CnpjGenerator` com opções padrão e sobrescritas por chamada
- ✅ **Sobrescritas por palavra-chave**: Passe `format:`, `prefix:` e `type:` em `cnpj_gen`, `CnpjGenerator#generate` e nos construtores
- ✅ **Dependências mínimas**: Apenas [`cnpj-dv`](https://rubygems.org/gems/cnpj-dv) e [`br-utils-commons`](https://rubygems.org/gems/br-utils-commons)
- ✅ **Tratamento de erros**: Uso incorreto da API vs erros de domínio, com marcador `BrUtilsCommons::Error` para captura em toda a biblioteca

## Instalação

Instale a gem diretamente:

```bash
gem install cnpj-gen
```

Ou adicione ao seu `Gemfile` e execute `bundle install`:

```ruby
gem 'cnpj-gen'
```

## Require

```ruby
require 'cnpj-gen'
```

## Início rápido

```ruby
require 'cnpj-gen'

CnpjGen.cnpj_gen                       # => ex.: "AB123CDE000155" (14 caracteres alfanuméricos)

CnpjGen.cnpj_gen(format: true)         # => ex.: "AB.123.CDE/0001-55"

CnpjGen.cnpj_gen(prefix: '45623767')   # => ex.: "45623767ABCD96"
CnpjGen.cnpj_gen(                      # => ex.: "45.623.767/ABCD-96"
  prefix: '45623767',
  format: true
)

CnpjGen.cnpj_gen(type: 'numeric')      # => ex.: "65453043000178" (apenas dígitos)
CnpjGen.cnpj_gen(type: 'alphabetic')   # => ex.: "ABCDEFGHIJKL80" (apenas letras, exceto dígitos verificadores)
```

As opções também podem ser passadas como `Hash`:

```ruby
CnpjGen.cnpj_gen({ format: true, type: 'numeric' })
```

## Utilização

Os pontos principais são o helper de módulo `CnpjGen.cnpj_gen`, a classe `CnpjGen::CnpjGenerator` e a classe de opções `CnpjGen::CnpjGeneratorOptions`.

### Opções do gerador

Todas as opções são opcionais:

| Opção | Tipo | Padrão | Descrição |
|--------|------|---------|-------------|
| `format` | `Boolean` | `false` | Se truthy, retorna o CNPJ gerado no formato padrão (`00.000.000/0000-00`). Valores não booleanos são convertidos (`false`, `''` e `0` viram `false`; demais valores viram truthy). |
| `prefix` | `String` | `''` | String inicial parcial (0–12 caracteres alfanuméricos). Apenas alfanuméricos são mantidos e convertidos para maiúsculas; os caracteres faltantes são gerados aleatoriamente e os dígitos verificadores são calculados. |
| `type` | `String` | `'alphanumeric'` | Conjunto de caracteres da parte gerada aleatoriamente (o `prefix` é mantido após sanitização). Deve ser um de `'numeric'`, `'alphabetic'` ou `'alphanumeric'`. **Os dígitos verificadores são sempre numéricos.** |

Regras do prefixo: a base (primeiros 8 caracteres) e a filial (caracteres 9–12) não podem ser todos zeros; 12 dígitos repetidos (ex.: `777777777777`) também não são permitidos.

`nil` é aceito como argumento nomeado em `cnpj_gen`, `CnpjGenerator.new`, `CnpjGenerator#generate` e `CnpjGeneratorOptions.new`/`#set` — significa apenas "sem sobrescrita para esta opção". **Não** é aceito pelos setters de propriedade de `CnpjGeneratorOptions` (`options.format = valor`, `options.prefix = valor`, `options.type = valor`): chamar um setter com `nil` diretamente lança `CnpjGen::CnpjGeneratorOptionsTypeError`. Para redefinir uma propriedade ao seu valor padrão via setter, passe a constante literal, ex.: `options.format = CnpjGen::CnpjGeneratorOptions::DEFAULT_FORMAT`.

### `CnpjGen.cnpj_gen` (helper)

Gera uma string de CNPJ válida. Sem opções, retorna um CNPJ alfanumérico de 14 caracteres. É um atalho para `CnpjGen::CnpjGenerator.new(...).generate`.

- **`options`** (opcional): instância de `CnpjGen::CnpjGeneratorOptions`, `Hash` de chaves de opção ou `nil`. Veja [Opções do gerador](#opções-do-gerador).
- **`format`**, **`prefix`**, **`type`** (argumentos nomeados): Usados apenas quando `options` é omitido (`nil`). Passar `options` **e** qualquer um desses argumentos nomeados não-`nil` ao mesmo tempo gera `CnpjGen::CnpjGeneratorInvalidArgumentCombinationException` — as duas formas de passar opções nunca são mescladas entre si.

### `CnpjGen::CnpjGenerator` (classe)

Para padrões reutilizáveis ou sobrescritas por chamada, use a classe:

```ruby
require 'cnpj-gen'

generator = CnpjGen::CnpjGenerator.new(type: 'numeric', format: true)

generator.generate                       # => ex.: "73.008.535/0005-06"
generator.generate(prefix: '12345678')   # sobrescrita apenas nesta chamada
generator.options                        # opções padrão atuais (CnpjGen::CnpjGeneratorOptions)
```

- **`initialize(options = nil, **keywords)`**: Opções padrão opcionais. Quando `options` é fornecido isoladamente (instância de `CnpjGen::CnpjGeneratorOptions` ou `Hash`), ele determina as opções padrão; uma instância de `CnpjGen::CnpjGeneratorOptions` é armazenada por referência (mutações posteriores afetam futuras chamadas de `generate` que não passarem opções por chamada), enquanto um `Hash` cria uma nova instância. Quando `options` é omitido (`nil`), as opções padrão são construídas exclusivamente a partir dos argumentos nomeados (`format:`, `prefix:`, `type:`). Passar `options` junto com qualquer argumento nomeado não `nil` gera `CnpjGen::CnpjGeneratorInvalidArgumentCombinationException`, em vez de ignorar os argumentos nomeados silenciosamente.
- **`generate(options = nil, **keywords)`**: Retorna um CNPJ válido. `options` e os argumentos nomeados nunca são mesclados: um `options` fornecido isoladamente sobrescreve totalmente os padrões da instância nesta chamada; caso contrário, qualquer argumento nomeado fornecido sobrescreve os padrões da instância nesta chamada. Quando nenhum dos dois é fornecido, os padrões da instância são usados como estão. Os padrões da instância nunca são alterados por uma sobrescrita pontual. Passar `options` junto com qualquer argumento nomeado não `nil` gera `CnpjGen::CnpjGeneratorInvalidArgumentCombinationException`.
- **`options`**: Reader que retorna as opções padrão usadas quando não há opções por chamada (mesma instância usada internamente; mutá-la afeta futuras chamadas de `generate`).

Opções padrão na instância; sobrescritas por chamada:

```ruby
require 'cnpj-gen'

generator = CnpjGen::CnpjGenerator.new(format: true)

generator.generate                  # CNPJ formatado
generator.generate(format: false)   # somente nesta chamada: sem formato
generator.generate                  # volta ao padrão da instância
```

### `CnpjGen::CnpjGeneratorOptions` (classe)

Armazena opções (`format`, `prefix`, `type`) com validação e suporte a mesclagem:

```ruby
require 'cnpj-gen'

options = CnpjGen::CnpjGeneratorOptions.new(
  prefix: 'AB123XYZ',
  type: 'numeric',
  format: true
)
options.prefix   # => "AB123XYZ"
options.type     # => "numeric"
options.format   # => true
options.set(format: false)  # mescla e retorna self
options.all      # => { format: false, prefix: "AB123XYZ", type: "numeric" }

# Redefinir uma propriedade ao seu valor padrão exige a constante literal —
# um `nil` direto no setter lança CnpjGen::CnpjGeneratorOptionsTypeError:
options.format = CnpjGen::CnpjGeneratorOptions::DEFAULT_FORMAT
```

- **`initialize(*options, **keywords)`**: Cada argumento posicional `options` (um `Hash` ou outra instância de `CnpjGen::CnpjGeneratorOptions`) é combinado da esquerda para a direita — os últimos prevalecem — e então os argumentos nomeados (`format:`, `prefix:`, `type:`) são aplicados por cima com a maior precedência. Em cada etapa, um valor `nil` para uma dada chave é ignorado em favor do que já foi resolvido. Qualquer opção ainda não resolvida recebe seu valor `DEFAULT_*`.
- **`format`**, **`prefix`**, **`type`**: Acessores com setters; `prefix` é validado (base/filial inelegíveis, dígitos repetidos). Os setters **nunca aceitam `nil`** — passe a constante `DEFAULT_*` correspondente (ex.: `CnpjGeneratorOptions::DEFAULT_PREFIX`) para redefinir uma propriedade explicitamente.
- **`set(*options, **keywords)`**: Atualiza várias opções de uma vez, usando a mesma resolução de `initialize` (combinação seguida de argumentos nomeados, ignorando `nil`). Qualquer opção não resolvida após a combinação mantém seu valor **atual** na instância (uma atualização parcial, não uma reinicialização). Retorna `self`.
- **`all`**: Cópia superficial em `Hash` das opções atuais (`:format`, `:prefix`, `:type`).

## API

### Exportações

Após `require 'cnpj-gen'`:

- **`CnpjGen.cnpj_gen`**: `(options = nil, **keywords) -> String` — helper de conveniência.
- **`CnpjGen::CnpjGenerator`**: Classe para gerar CNPJ com opções padrão e sobrescritas por chamada.
- **`CnpjGen::CnpjGeneratorOptions`**: Classe que armazena opções com validação e mesclagem.
- **`CnpjGen::CNPJ_LENGTH`**: `14` (constante).
- **`CnpjGen::CNPJ_PREFIX_MAX_LENGTH`**: `12` (constante).
- **`CnpjGen::CNPJ_TYPE_VALUES`**: `%w[alphabetic alphanumeric numeric]` — valores permitidos para `type`.
- **`CnpjGen::VERSION`**: string da versão da gem.
- **Erros**: `BrUtilsCommons::Error`, `CnpjGen::CnpjGeneratorException`, `CnpjGen::CnpjGeneratorInvalidArgumentCombinationException`, `CnpjGen::CnpjGeneratorOptionsTypeError`, `CnpjGen::CnpjGeneratorOptionPrefixInvalidException`/`CnpjGen::CnpjGeneratorOptionTypeInvalidException`.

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
| `CnpjGen::CnpjGeneratorInvalidArgumentCombinationException` | `BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (+ `include BrUtilsCommons::Error`) | Uso incorreto da API | Lançado quando os pontos de entrada do gerador recebem tanto uma instância/Hash de opções quanto qualquer argumento nomeado não `nil`. |
| `CnpjGen::CnpjGeneratorOptionsTypeError` | `CnpjGen::CnpjGeneratorTypeError < TypeError` (+ `include BrUtilsCommons::Error`) | Uso incorreto da API | Lançado quando uma opção do gerador de CNPJ tem um tipo inválido. |
| `CnpjGen::CnpjGeneratorOptionPrefixInvalidException` | `CnpjGen::CnpjGeneratorException < RangeError` (+ `include BrUtilsCommons::Error`) | Erro de domínio | Lançado quando `prefix` é inelegível (base ID zerado, branch ID zerado ou 12 dígitos repetidos). |
| `CnpjGen::CnpjGeneratorOptionTypeInvalidException` | `CnpjGen::CnpjGeneratorException < RangeError` (+ `include BrUtilsCommons::Error`) | Erro de domínio | Lançado quando `type` não é um dos valores permitidos (`alphabetic`, `alphanumeric`, `numeric`). |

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

#### `CnpjGen::CnpjGeneratorException`

- **Herança:** `CnpjGen::CnpjGeneratorException < BrUtilsCommons::CnpjUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Erro de domínio — ancestral para todas as falhas de domínio de `cnpj-gen`.
- **Quando é lançado:** Não é lançado diretamente; prefira lançar ou construir uma subclasse folha.
- **Exemplo:** Prefira uma subclasse folha concreta em vez de lançar `CnpjGen::CnpjGeneratorException` diretamente.
- **Como capturar:**

```ruby
rescue CnpjGen::CnpjGeneratorException
  # toda falha de domínio deste pacote
```

#### `CnpjGen::CnpjGeneratorTypeError`

- **Herança:** `CnpjGen::CnpjGeneratorTypeError < BrUtilsCommons::CnpjUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — ancestral para violações de contrato de tipo.
- **Quando é lançado:** Não é lançado diretamente; prefira lançar uma subclasse folha.
- **Exemplo:** Prefira as subclasses folha de `CnpjGen::CnpjGeneratorTypeError` em vez de lançar `CnpjGen::CnpjGeneratorTypeError` diretamente.
- **Como capturar:**

```ruby
rescue CnpjGen::CnpjGeneratorTypeError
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

#### `CnpjGen::CnpjGeneratorInvalidArgumentCombinationException`

- **Herança:** `CnpjGen::CnpjGeneratorInvalidArgumentCombinationException < BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — o chamador misturou padrões de argumentos mutuamente exclusivos.
- **Quando é lançado:** Lançado quando os pontos de entrada do gerador recebem tanto uma instância/Hash de opções quanto qualquer argumento nomeado não `nil`.
- **Exemplo:**

```ruby
CnpjGen::CnpjGenerator.new({ format: true }, prefix: 'AB')   # raises CnpjGen::CnpjGeneratorInvalidArgumentCombinationException
```

- **Como capturar:**

```ruby
rescue CnpjGen::CnpjGeneratorInvalidArgumentCombinationException
  # exatamente este modo de falha

rescue BrUtilsCommons::BrUtilsArgumentError
  # ancestral mais amplo que cobre esta família
```

#### `CnpjGen::CnpjGeneratorOptionsTypeError`

- **Herança:** `CnpjGen::CnpjGeneratorOptionsTypeError < CnpjGen::CnpjGeneratorTypeError < BrUtilsCommons::CnpjUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — o chamador passou um valor de tipo incorreto.
- **Quando é lançado:** Lançado quando uma opção do gerador de CNPJ tem um tipo inválido.
- **Exemplo:**

```ruby
CnpjGen.cnpj_gen(prefix: 123)   # raises CnpjGen::CnpjGeneratorOptionsTypeError
```

- **Como capturar:**

```ruby
rescue CnpjGen::CnpjGeneratorOptionsTypeError
  # exatamente este modo de falha

rescue CnpjGen::CnpjGeneratorTypeError
  # ancestral mais amplo que cobre esta família
```

#### `CnpjGen::CnpjGeneratorOptionPrefixInvalidException`

- **Herança:** `CnpjGen::CnpjGeneratorOptionPrefixInvalidException < CnpjGen::CnpjGeneratorException < BrUtilsCommons::CnpjUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Erro de domínio — um valor de opção do gerador viola uma regra de negócio.
- **Quando é lançado:** Lançado quando `prefix` é inelegível (base ID zerado, branch ID zerado ou 12 dígitos repetidos).
- **Exemplo:**

```ruby
CnpjGen.cnpj_gen(prefix: '00000000')   # raises CnpjGen::CnpjGeneratorOptionPrefixInvalidException
```

- **Como capturar:**

```ruby
rescue CnpjGen::CnpjGeneratorOptionPrefixInvalidException
  # exatamente este modo de falha

rescue CnpjGen::CnpjGeneratorException
  # ancestral mais amplo que cobre esta família
```

#### `CnpjGen::CnpjGeneratorOptionTypeInvalidException`

- **Herança:** `CnpjGen::CnpjGeneratorOptionTypeInvalidException < CnpjGen::CnpjGeneratorException < BrUtilsCommons::CnpjUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Erro de domínio — um valor de opção não é um dos valores enumerados permitidos.
- **Quando é lançado:** Lançado quando `type` não é um dos valores permitidos (`alphabetic`, `alphanumeric`, `numeric`).
- **Exemplo:**

```ruby
CnpjGen.cnpj_gen(type: 'invalid')   # raises CnpjGen::CnpjGeneratorOptionTypeInvalidException
```

- **Como capturar:**

```ruby
rescue CnpjGen::CnpjGeneratorOptionTypeInvalidException
  # exatamente este modo de falha

rescue CnpjGen::CnpjGeneratorException
  # ancestral mais amplo que cobre esta família
```

#### Granularidade de captura

Cada nível é mostrado como um exemplo independente (não os combine em uma única escada de `rescue` — um tratamento nativo amplo tornaria cláusulas mais estreitas inalcançáveis).

```ruby
require 'cnpj-gen'

# 1) Classe nativa — captura erros de uso incorreto desse tipo, inclusive erros de fora da biblioteca.
begin
  CnpjGen.cnpj_gen(prefix: 123)
rescue TypeError
  # `CnpjGen::CnpjGeneratorOptionsTypeError` e qualquer outro TypeError (da biblioteca ou não)
end
```

```ruby
require 'cnpj-gen'

# 1) Classe nativa — captura erros de uso incorreto desse tipo, inclusive erros de fora da biblioteca.
begin
  CnpjGen::CnpjGenerator.new({ format: true }, prefix: 'AB')
rescue ArgumentError
  # `CnpjGen::CnpjGeneratorInvalidArgumentCombinationException` e qualquer outro ArgumentError (da biblioteca ou não)
end
```

```ruby
require 'cnpj-gen'

# 1) Classe nativa — captura erros de domínio desse tipo, inclusive erros de fora da biblioteca.
begin
  CnpjGen.cnpj_gen(prefix: '00000000')
rescue RangeError
  # `CnpjGen::CnpjGeneratorOptionPrefixInvalidException`, `CnpjGen::CnpjGeneratorOptionTypeInvalidException` e qualquer outro RangeError (da biblioteca ou não)
end
```

```ruby
require 'cnpj-gen'

# 2) Ancestral de domínio do pacote — captura todas as violações de regra de negócio deste pacote.
begin
  CnpjGen.cnpj_gen(prefix: '00000000')
rescue CnpjGen::CnpjGeneratorException
  # `CnpjGen::CnpjGeneratorOptionPrefixInvalidException`, `CnpjGen::CnpjGeneratorOptionTypeInvalidException`, e outras folhas de domínio deste pacote
end
```

```ruby
require 'cnpj-gen'

# 3) BrUtilsCommons::Error — captura tudo que qualquer pacote BR Utils lança, independente da ancestralidade nativa.
begin
  CnpjGen::CnpjGenerator.new({ format: true }, prefix: 'AB')
rescue BrUtilsCommons::Error
  # todo erro customizado que inclui BrUtilsCommons::Error
end
```

```ruby
require 'cnpj-gen'

# 4) Classe folha específica — captura apenas aquele modo de falha exato.
begin
  CnpjGen::CnpjGenerator.new({ format: true }, prefix: 'AB')
rescue CnpjGen::CnpjGeneratorInvalidArgumentCombinationException
  # apenas CnpjGen::CnpjGeneratorInvalidArgumentCombinationException
end
```

#### Atributos notáveis

Atributos estruturados em erros lançados ou construídos:

- `CnpjGen::CnpjGeneratorOptionPrefixInvalidException`: `actual_input`, `reason`
- `CnpjGen::CnpjGeneratorOptionTypeInvalidException`: `actual_input`, `expected_values`
- `CnpjGen::CnpjGeneratorOptionsTypeError`: `option_name`, `actual_input`, `actual_type`, `expected_type`

### Outros recursos disponíveis

- **`CnpjGen::CnpjGeneratorOptions::CNPJ_LENGTH`**: `14`.
- **`CnpjGen::CnpjGeneratorOptions::CNPJ_PREFIX_MAX_LENGTH`**: `12`.
- **`CnpjGen::CnpjGeneratorOptions::DEFAULT_FORMAT`**, **`DEFAULT_PREFIX`**, **`DEFAULT_TYPE`**: Constantes de padrão no nível da classe.

## Contribuição e suporte

Contribuições são bem-vindas! Consulte as [Diretrizes de contribuição](https://github.com/LacusSolutions/br-utils-ruby/blob/main/CONTRIBUTING.md). Se este projeto for útil para você, considere:

- ⭐ Dar uma estrela no repositório
- 🤝 Contribuir com o código
- 💡 [Sugerir novos recursos](https://github.com/LacusSolutions/br-utils-ruby/issues)
- 🐛 [Reportar bugs](https://github.com/LacusSolutions/br-utils-ruby/issues)

## Licença

Este projeto está licenciado sob a MIT License — consulte o arquivo [LICENSE](https://github.com/LacusSolutions/br-utils-ruby/blob/main/LICENSE).

## Changelog

Veja o [CHANGELOG](./CHANGELOG.md) para histórico de versões e alterações.

---

Feito com ❤️ por [Lacus Solutions](https://github.com/LacusSolutions)
