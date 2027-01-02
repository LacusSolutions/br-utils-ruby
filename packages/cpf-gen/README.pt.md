![cpf-gen para Ruby](https://br-utils.vercel.app/img/cover_cpf-gen.jpg)

> 🌎 [Access documentation in English](./README.md)

Utilitário em Ruby para gerar CPFs válidos (Cadastro de Pessoa Física).

## Recursos

- ✅ **CPF numérico**: Gera CPF de 11 dígitos numéricos com dígitos verificadores válidos
- ✅ **Prefixo opcional**: Informe de 0 a 9 dígitos para fixar o início do CPF e gerar o restante com dígitos verificadores válidos
- ✅ **Formatação**: Opção de retornar a string no formato padrão (`000.000.000-00`)
- ✅ **Gerador reutilizável**: Classe `CpfGen::CpfGenerator` com opções padrão e sobrescritas por chamada
- ✅ **Sobrescritas por palavra-chave**: Passe `format:` e `prefix:` em `cpf_gen`, `CpfGenerator#generate` e nos construtores
- ✅ **Dependências mínimas**: Apenas [`cpf-dv`](https://rubygems.org/gems/cpf-dv) e [`br-utils-commons`](https://rubygems.org/gems/br-utils-commons)
- ✅ **Tratamento de erros**: Uso incorreto da API vs erros de domínio, com marcador `BrUtilsCommons::Error` para captura em toda a biblioteca

## Instalação

Instale a gem diretamente:

```bash
gem install cpf-gen
```

Ou adicione ao seu `Gemfile` e execute `bundle install`:

```ruby
gem 'cpf-gen'
```

## Require

```ruby
require 'cpf-gen'
```

## Início rápido

```ruby
require 'cpf-gen'

CpfGen.cpf_gen                        # => ex.: "47844241055" (11 dígitos numéricos)

CpfGen.cpf_gen(format: true)          # => ex.: "005.265.352-88"

CpfGen.cpf_gen(prefix: '528250911')   # => ex.: "52825091138"
CpfGen.cpf_gen(                       # => ex.: "528.250.911-38"
  prefix: '528250911',
  format: true
)
```

As opções também podem ser passadas como `Hash`:

```ruby
CpfGen.cpf_gen({ format: true, prefix: '528250911' })
```

## Utilização

Os pontos principais são o helper de módulo `CpfGen.cpf_gen`, a classe `CpfGen::CpfGenerator` e a classe de opções `CpfGen::CpfGeneratorOptions`.

### Opções do gerador

Todas as opções são opcionais:

| Opção | Tipo | Padrão | Descrição |
|--------|------|---------|-------------|
| `format` | `Boolean` | `false` | Se truthy, retorna o CPF gerado no formato padrão (`000.000.000-00`). Valores não booleanos são convertidos (`false`, `''` e `0` viram `false`; demais valores viram truthy). |
| `prefix` | `String` | `''` | String inicial parcial (0–9 dígitos). Apenas dígitos são mantidos; os caracteres faltantes são gerados aleatoriamente e os dígitos verificadores são calculados. Prefixos com mais de 9 dígitos são truncados silenciosamente. |

Regras do prefixo: a base (primeiros 9 dígitos) não pode ser toda zerada; 9 dígitos repetidos (ex.: `999999999`) não são permitidos. Prefixos com menos de 9 dígitos nunca são rejeitados por essas regras (ex.: `"00000000"` e `"11111111"` são permitidos).

`nil` é aceito como argumento nomeado em `cpf_gen`, `CpfGenerator.new`, `CpfGenerator#generate` e `CpfGeneratorOptions.new`/`#set` — significa apenas "sem sobrescrita para esta opção". **Não** é aceito pelos setters de propriedade de `CpfGeneratorOptions` (`options.format = valor`, `options.prefix = valor`): chamar um setter com `nil` diretamente lança `CpfGen::CpfGeneratorOptionsTypeError`. Para redefinir uma propriedade ao seu valor padrão via setter, passe a constante literal, ex.: `options.format = CpfGen::CpfGeneratorOptions::DEFAULT_FORMAT`.

### `CpfGen.cpf_gen` (helper)

Gera uma string de CPF válida. Sem opções, retorna um CPF numérico de 11 dígitos. É um atalho para `CpfGen::CpfGenerator.new(...).generate`.

- **`options`** (opcional): instância de `CpfGen::CpfGeneratorOptions`, `Hash` de chaves de opção ou `nil`. Veja [Opções do gerador](#opções-do-gerador).
- **`format`**, **`prefix`** (argumentos nomeados): Usados apenas quando `options` é omitido (`nil`). Passar `options` **e** qualquer um desses argumentos nomeados não-`nil` ao mesmo tempo gera `CpfGen::CpfGeneratorInvalidArgumentCombinationException` — as duas formas de passar opções nunca são mescladas entre si.

### `CpfGen::CpfGenerator` (classe)

Para padrões reutilizáveis ou sobrescritas por chamada, use a classe:

```ruby
require 'cpf-gen'

generator = CpfGen::CpfGenerator.new(format: true)

generator.generate                     # => ex.: "005.265.352-88"
generator.generate(prefix: '123456')   # sobrescrita apenas nesta chamada
generator.options                      # opções padrão atuais (CpfGen::CpfGeneratorOptions)
```

- **`initialize(options = nil, **keywords)`**: Opções padrão opcionais. Quando `options` é fornecido isoladamente (instância de `CpfGen::CpfGeneratorOptions` ou `Hash`), ele determina as opções padrão; uma instância de `CpfGen::CpfGeneratorOptions` é armazenada por referência (mutações posteriores afetam futuras chamadas de `generate` que não passarem opções por chamada), enquanto um `Hash` cria uma nova instância. Quando `options` é omitido (`nil`), as opções padrão são construídas exclusivamente a partir dos argumentos nomeados (`format:`, `prefix:`). Passar `options` junto com qualquer argumento nomeado não `nil` gera `CpfGen::CpfGeneratorInvalidArgumentCombinationException`, em vez de ignorar os argumentos nomeados silenciosamente.
- **`generate(options = nil, **keywords)`**: Retorna um CPF válido. `options` e os argumentos nomeados nunca são mesclados: um `options` fornecido isoladamente sobrescreve totalmente os padrões da instância nesta chamada; caso contrário, qualquer argumento nomeado fornecido sobrescreve os padrões da instância nesta chamada. Quando nenhum dos dois é fornecido, os padrões da instância são usados como estão. Os padrões da instância nunca são alterados por uma sobrescrita pontual. Passar `options` junto com qualquer argumento nomeado não `nil` gera `CpfGen::CpfGeneratorInvalidArgumentCombinationException`.
- **`options`**: Reader que retorna as opções padrão usadas quando não há opções por chamada (mesma instância usada internamente; mutá-la afeta futuras chamadas de `generate`).

Opções padrão na instância; sobrescritas por chamada:

```ruby
require 'cpf-gen'

generator = CpfGen::CpfGenerator.new(format: true)

generator.generate                  # CPF formatado
generator.generate(format: false)   # somente nesta chamada: sem formato
generator.generate                  # volta ao padrão da instância
```

### `CpfGen::CpfGeneratorOptions` (classe)

Armazena opções (`format`, `prefix`) com validação e suporte a mesclagem:

```ruby
require 'cpf-gen'

options = CpfGen::CpfGeneratorOptions.new(
  prefix: '123456',
  format: true
)
options.prefix               # => "123456"
options.format               # => true
options.set(format: false)   # mescla e retorna self
options.all                  # => { format: false, prefix: "123456" }

# Redefinir uma propriedade ao seu valor padrão exige a constante literal —
# um `nil` direto no setter lança CpfGen::CpfGeneratorOptionsTypeError:
options.format = CpfGen::CpfGeneratorOptions::DEFAULT_FORMAT
```

- **`initialize(*options, **keywords)`**: Cada argumento posicional `options` (um `Hash` ou outra instância de `CpfGen::CpfGeneratorOptions`) é combinado da esquerda para a direita — os últimos prevalecem — e então os argumentos nomeados (`format:`, `prefix:`) são aplicados por cima com a maior precedência. Em cada etapa, um valor `nil` para uma dada chave é ignorado em favor do que já foi resolvido. Qualquer opção ainda não resolvida recebe seu valor `DEFAULT_*`.
- **`format`**, **`prefix`**: Acessores com setters; `prefix` é validado (base zerada, dígitos repetidos). Os setters **nunca aceitam `nil`** — passe a constante `DEFAULT_*` correspondente (ex.: `CpfGeneratorOptions::DEFAULT_PREFIX`) para redefinir uma propriedade explicitamente.
- **`set(*options, **keywords)`**: Atualiza várias opções de uma vez, usando a mesma resolução de `initialize` (combinação seguida de argumentos nomeados, ignorando `nil`). Qualquer opção não resolvida após a combinação mantém seu valor **atual** na instância (uma atualização parcial, não uma reinicialização). Retorna `self`.
- **`all`**: Cópia superficial em `Hash` das opções atuais (`:format`, `:prefix`).

## API

### Exportações

Após `require 'cpf-gen'`:

- **`CpfGen.cpf_gen`**: `(options = nil, **keywords) -> String` — helper de conveniência.
- **`CpfGen::CpfGenerator`**: Classe para gerar CPF com opções padrão e sobrescritas por chamada.
- **`CpfGen::CpfGeneratorOptions`**: Classe que armazena opções com validação e mesclagem.
- **`CpfGen::CPF_LENGTH`**: `11` (constante).
- **`CpfGen::CPF_PREFIX_MAX_LENGTH`**: `9` (constante).
- **`CpfGen::VERSION`**: string da versão da gem.
- **Erros**: `BrUtilsCommons::Error`, `CpfGen::CpfGeneratorException`, `CpfGen::CpfGeneratorInvalidArgumentCombinationException`, `CpfGen::CpfGeneratorOptionsTypeError`, `CpfGen::CpfGeneratorOptionPrefixInvalidException`.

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
| `CpfGen::CpfGeneratorInvalidArgumentCombinationException` | `BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (+ `include BrUtilsCommons::Error`) | Uso incorreto da API | Lançado quando os pontos de entrada do gerador recebem tanto uma instância/Hash de opções quanto qualquer argumento nomeado não `nil`. |
| `CpfGen::CpfGeneratorOptionsTypeError` | `CpfGen::CpfGeneratorTypeError < TypeError` (+ `include BrUtilsCommons::Error`) | Uso incorreto da API | Lançado quando uma opção do gerador de CPF tem um tipo inválido. |
| `CpfGen::CpfGeneratorOptionPrefixInvalidException` | `CpfGen::CpfGeneratorException < RangeError` (+ `include BrUtilsCommons::Error`) | Erro de domínio | Lançado quando `prefix` é inelegível (base ID zerado ou 9 dígitos repetidos). |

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

#### `CpfGen::CpfGeneratorException`

- **Herança:** `CpfGen::CpfGeneratorException < BrUtilsCommons::CpfUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Erro de domínio — ancestral para todas as falhas de domínio de `cpf-gen`.
- **Quando é lançado:** Não é lançado diretamente; prefira lançar ou construir uma subclasse folha.
- **Exemplo:** Prefira uma subclasse folha concreta em vez de lançar `CpfGen::CpfGeneratorException` diretamente.
- **Como capturar:**

```ruby
rescue CpfGen::CpfGeneratorException
  # toda falha de domínio deste pacote
```

#### `CpfGen::CpfGeneratorTypeError`

- **Herança:** `CpfGen::CpfGeneratorTypeError < BrUtilsCommons::CpfUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — ancestral para violações de contrato de tipo.
- **Quando é lançado:** Não é lançado diretamente; prefira lançar uma subclasse folha.
- **Exemplo:** Prefira as subclasses folha de `CpfGen::CpfGeneratorTypeError` em vez de lançar `CpfGen::CpfGeneratorTypeError` diretamente.
- **Como capturar:**

```ruby
rescue CpfGen::CpfGeneratorTypeError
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

#### `CpfGen::CpfGeneratorInvalidArgumentCombinationException`

- **Herança:** `CpfGen::CpfGeneratorInvalidArgumentCombinationException < BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — o chamador misturou padrões de argumentos mutuamente exclusivos.
- **Quando é lançado:** Lançado quando os pontos de entrada do gerador recebem tanto uma instância/Hash de opções quanto qualquer argumento nomeado não `nil`.
- **Exemplo:**

```ruby
CpfGen::CpfGenerator.new({ format: true }, prefix: '12')   # raises CpfGen::CpfGeneratorInvalidArgumentCombinationException
```

- **Como capturar:**

```ruby
rescue CpfGen::CpfGeneratorInvalidArgumentCombinationException
  # exatamente este modo de falha

rescue BrUtilsCommons::BrUtilsArgumentError
  # ancestral mais amplo que cobre esta família
```

#### `CpfGen::CpfGeneratorOptionsTypeError`

- **Herança:** `CpfGen::CpfGeneratorOptionsTypeError < CpfGen::CpfGeneratorTypeError < BrUtilsCommons::CpfUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Uso incorreto da API — o chamador passou um valor de tipo incorreto.
- **Quando é lançado:** Lançado quando uma opção do gerador de CPF tem um tipo inválido.
- **Exemplo:**

```ruby
CpfGen.cpf_gen(prefix: 123)   # raises CpfGen::CpfGeneratorOptionsTypeError
```

- **Como capturar:**

```ruby
rescue CpfGen::CpfGeneratorOptionsTypeError
  # exatamente este modo de falha

rescue CpfGen::CpfGeneratorTypeError
  # ancestral mais amplo que cobre esta família
```

#### `CpfGen::CpfGeneratorOptionPrefixInvalidException`

- **Herança:** `CpfGen::CpfGeneratorOptionPrefixInvalidException < CpfGen::CpfGeneratorException < BrUtilsCommons::CpfUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (inclui `BrUtilsCommons::Error`)
- **Categoria:** Erro de domínio — um valor de opção do gerador viola uma regra de negócio.
- **Quando é lançado:** Lançado quando `prefix` é inelegível (base ID zerado ou 9 dígitos repetidos).
- **Exemplo:**

```ruby
CpfGen.cpf_gen(prefix: '000000000')   # raises CpfGen::CpfGeneratorOptionPrefixInvalidException
```

- **Como capturar:**

```ruby
rescue CpfGen::CpfGeneratorOptionPrefixInvalidException
  # exatamente este modo de falha

rescue CpfGen::CpfGeneratorException
  # ancestral mais amplo que cobre esta família
```

#### Granularidade de captura

Cada nível é mostrado como um exemplo independente (não os combine em uma única escada de `rescue` — um tratamento nativo amplo tornaria cláusulas mais estreitas inalcançáveis).

```ruby
require 'cpf-gen'

# 1) Classe nativa — captura erros de uso incorreto desse tipo, inclusive erros de fora da biblioteca.
begin
  CpfGen.cpf_gen(prefix: 123)
rescue TypeError
  # `CpfGen::CpfGeneratorOptionsTypeError` e qualquer outro TypeError (da biblioteca ou não)
end
```

```ruby
require 'cpf-gen'

# 1) Classe nativa — captura erros de uso incorreto desse tipo, inclusive erros de fora da biblioteca.
begin
  CpfGen::CpfGenerator.new({ format: true }, prefix: '12')
rescue ArgumentError
  # `CpfGen::CpfGeneratorInvalidArgumentCombinationException` e qualquer outro ArgumentError (da biblioteca ou não)
end
```

```ruby
require 'cpf-gen'

# 1) Classe nativa — captura erros de domínio desse tipo, inclusive erros de fora da biblioteca.
begin
  CpfGen.cpf_gen(prefix: '000000000')
rescue RangeError
  # `CpfGen::CpfGeneratorOptionPrefixInvalidException` e qualquer outro RangeError (da biblioteca ou não)
end
```

```ruby
require 'cpf-gen'

# 2) Ancestral de domínio do pacote — captura todas as violações de regra de negócio deste pacote.
begin
  CpfGen.cpf_gen(prefix: '000000000')
rescue CpfGen::CpfGeneratorException
  # `CpfGen::CpfGeneratorOptionPrefixInvalidException`, e outras folhas de domínio deste pacote
end
```

```ruby
require 'cpf-gen'

# 3) BrUtilsCommons::Error — captura tudo que qualquer pacote BR Utils lança, independente da ancestralidade nativa.
begin
  CpfGen::CpfGenerator.new({ format: true }, prefix: '12')
rescue BrUtilsCommons::Error
  # todo erro customizado que inclui BrUtilsCommons::Error
end
```

```ruby
require 'cpf-gen'

# 4) Classe folha específica — captura apenas aquele modo de falha exato.
begin
  CpfGen::CpfGenerator.new({ format: true }, prefix: '12')
rescue CpfGen::CpfGeneratorInvalidArgumentCombinationException
  # apenas CpfGen::CpfGeneratorInvalidArgumentCombinationException
end
```

#### Atributos notáveis

Atributos estruturados em erros lançados ou construídos:

- `CpfGen::CpfGeneratorOptionPrefixInvalidException`: `actual_input`, `reason`
- `CpfGen::CpfGeneratorOptionsTypeError`: `option_name`, `actual_input`, `actual_type`, `expected_type`

### Outros recursos disponíveis

- **`CpfGen::CpfGeneratorOptions::CPF_LENGTH`**: `11`.
- **`CpfGen::CpfGeneratorOptions::CPF_PREFIX_MAX_LENGTH`**: `9`.
- **`CpfGen::CpfGeneratorOptions::DEFAULT_FORMAT`**, **`DEFAULT_PREFIX`**: Constantes de padrão no nível da classe.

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
