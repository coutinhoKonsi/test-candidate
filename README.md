# Candidate CRUD (Refactor) — Desafio Técnico Flutter/Dart

Este repositório contém um app Flutter **rodando** (CRUD simples de Clientes), porém **intencionalmente** com problemas de arquitetura e manutenção (controller gigante, uso excessivo de `setState`, lógica de UI misturada com regra, duplicação de filtros, etc).

## Como rodar

> Você usa FVM, então os comandos abaixo vêm com `fvm`.

1) Descompacte o zip.

2) **Se não existirem pastas nativas** (`android/`, `ios/`, `web/`), gere-as com o Flutter da sua máquina:
```bash
cd candidate_crud_refactor
fvm flutter create . --project-name candidate_crud_refactor --platforms=android,ios,web
```
> Isso não apaga `lib/`. Serve para garantir que as pastas nativas fiquem compatíveis com a sua versão do Flutter.

3) Instalar dependências:
```bash
fvm flutter pub get
```

4) Rodar:
```bash
fvm flutter run
```

## Telas
- Splash
- Login (fake)
- Lista de clientes (busca + filtro)
- Detalhe do cliente
- Form (criar/editar)
- Settings (extra)

---

# ENUNCIADO (para enviar ao candidato)

## Contexto
Você recebeu um app Flutter simples de **cadastro de clientes** (CRUD). Ele funciona, mas foi construído com pressa e hoje tem problemas de escalabilidade e manutenção.

Seu objetivo é **refatorar** o app para torná-lo mais **limpo, testável e sustentável**, mantendo o comportamento funcional.

## Escopo obrigatório (MVP)
1) **Rodar o app** e garantir que o fluxo atual continue funcionando:
   - Login fake
   - Listagem com busca e filtro “somente ativos”
   - Criar cliente
   - Editar cliente
   - Excluir cliente

2) Refatorar gerenciamento de estado e responsabilidades:
   - Remover o padrão “controller recebendo `setState`”
   - Reduzir/elimitar lógica de UI dentro do controller
   - Evitar duplicações (filtro/ordenação/validações repetidas)

3) Melhorar tratamento de erro e carregamento:
   - Padronizar UX de loading/erro
   - Evitar “recarregar tudo” sem necessidade

4) Adicionar testes mínimos:
   - Pelo menos 1 teste unitário de regra/validação **ou**
   - Teste do repositório **ou**
   - Teste do estado (ex: notifier/bloc/riverpod provider)

## Restrições
- Você pode escolher o padrão de arquitetura e state management que preferir (ex: `ChangeNotifier`, `ValueNotifier`, `Riverpod`, `Bloc`, etc).
- Pode reorganizar pastas, criar novas classes e separar camadas.
- Não precisa trocar UI/tema (a prioridade é **qualidade de código**).
- Evite over-engineering: prefira o design mais simples que resolva bem.

## Bônus (diferencial)
- Evitar race conditions na busca (debounce/cancelamento)
- Melhorar navegação (routes nomeadas)
- Melhorar modelo de erros (tipos, mensagens)
- Melhorar acessibilidade e UX (empty states, mensagens consistentes)

## Entregáveis
- Código refatorado
- README curto com:
  - Como rodar
  - O que você mudou e por quê
  - Trade-offs e próximos passos

## Critérios de avaliação (rubrica)
- **Arquitetura e separação de responsabilidades** (0–4)
- **Gerenciamento de estado**: previsibilidade e consistência (0–4)
- **Qualidade de código**: legibilidade, duplicações, nomes, coesão (0–4)
- **Tratamento de erros e UX** (0–3)
- **Testes**: utilidade e clareza (0–3)
- **Simplicidade**: sem complexidade desnecessária (0–2)

**Total: 20 pontos.**

Boa sorte!
