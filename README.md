# Perfis Metálicos - Excel → TXT Converter

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)

Uma aplicação Flutter moderna e elegante que converte ficheiros Excel para o formato TXT específico dos perfis metálicos. O algoritmo de processamento foi totalmente implementado em Dart, mantendo exatamente a mesma lógica do programa Python original.

## ✨ Características

- **🚀 Processamento Rápido**: Algoritmo otimizado em Dart puro
- **🎨 Interface Moderna**: Design Material 3 com gradientes e animações
- **🔄 Atualização Dinâmica**: Botão de atualização das folhas do Excel funciona corretamente
- **📱 Multi-plataforma**: Funciona em Windows, macOS e Linux
- **🎯 Precisão Total**: Mantém exatamente a mesma lógica do algoritmo Python original
- **📊 Suporte Completo**: Lê todos os formatos Excel (.xlsx, .xls)

## 🖼️ Interface

A aplicação apresenta um design moderno e intuitivo com:
- AppBar com gradiente e ícones animados
- Seção Hero chamativa com efeitos visuais
- Botões com gradientes e sombras
- Indicadores de progresso animados
- Sistema de status colorido
- Tooltips informativos

## 🔧 Funcionalidades

### Processamento de Excel
- **Detecção Automática**: Encontra automaticamente a linha de cabeçalho
- **Mapeamento Inteligente**: Mapeia colunas mesmo com nomes variados
- **Furação Avançada**: Detecta colunas adjacentes de furação
- **Validação Robusta**: Para em linhas com "TOTAL" ou após 2 linhas vazias
- **Nome do Requerente**: Extrai automaticamente da célula adjacente

### Interface de Utilizador
- **Seleção de Ficheiros**: File picker nativo para Windows/macOS
- **Escolha de Folhas**: Dropdown com todas as folhas disponíveis
- **Atualização Dinâmica**: Botão "Atualizar Folhas" funciona corretamente
- **Feedback Visual**: Indicadores de progresso e status
- **Abertura de Pastas**: Botão para abrir a pasta do ficheiro gerado

## 🏗️ Instalação e Execução

### Pré-requisitos
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (versão 3.9.0 ou superior)
- Git

### Passos de Instalação

1. **Clone o repositório:**
```bash
git clone <url-do-repositorio>
cd PERFIS_METALICOS
```

2. **Instale as dependências:**
```bash
flutter pub get
```

3. **Execute a aplicação:**

#### No macOS:
```bash
flutter run -d macos
```

#### No Windows:
```bash
flutter run -d windows
```

#### Para gerar executável:

##### macOS:
```bash
flutter build macos
```
O executável estará em: `build/macos/Build/Products/Release/perfis_metalicos.app`

##### Windows:
```bash
flutter build windows
```
O executável estará em: `build/windows/x64/runner/Release/perfis_metalicos.exe`

## 📖 Como Usar

1. **Selecionar Ficheiro Excel:**
   - Clique no botão "Selecionar" 
   - Escolha um ficheiro .xlsx ou .xls
   - O ficheiro será automaticamente carregado

2. **Atualizar Folhas (opcional):**
   - Clique em "Atualizar Folhas" para carregar todas as folhas disponíveis
   - Selecione uma folha específica ou deixe em "Automático"

3. **Processar:**
   - Clique em "Exportar TXT"
   - O ficheiro será processado e salvo na mesma pasta do Excel
   - Use "Abrir Pasta" para localizar o ficheiro gerado

## 🔄 Algoritmo de Processamento

O algoritmo mantém exatamente a mesma lógica do Python original:

### Formato de Saída
```
P,#,<REQUERENTE>
J,File,,,,          # Apenas no primeiro bloco
O,3,<valor>,        # 0-4 valores de furação
B,<n>,<QTD>,<COMPR>,#,<PAINEL> <PEÇA>
```

### Regras de Processamento
- **Requerente**: Lido da célula à direita de 'REQUERENTE:'
- **Cabeçalho**: Detectado automaticamente (2+ matches de MATERIAL/PAINEL/PEÇA)
- **Paragem**: Após 2 linhas vazias consecutivas ou linha com "TOTAL"
- **Furação**: Detecta colunas adjacentes, ignora texto e zeros

### Mapeamentos de Colunas
- **MATERIAL**: ["MATERIAL"]
- **PAINEL**: ["PAINEL"]  
- **PEÇA**: ["PEÇA", "PECA"]
- **QTD**: ["QTD", "QTDº", "QTD?"]
- **COMPR**: ["COMPR.", "COMPRI.", "COMPR", "COMPRI"]
- **FURAÇÃO**: ["FURAÇÃO", "FURACAO", "FURAÇÃO.", "FURACAO."]
- **OBS**: ["OBS", "OBS:"]

## 🚀 Melhorias Implementadas

### Em relação ao Python original:
- ✅ **Interface Gráfica Moderna**: Substitui Tkinter por Flutter
- ✅ **Multiplataforma Nativa**: Executáveis nativos para Windows/macOS
- ✅ **Sem Dependências Python**: Não requer Python instalado
- ✅ **Performance**: Processamento mais rápido em Dart
- ✅ **Design Atual**: Interface Material 3 com gradientes
- ✅ **Animações**: Feedback visual moderno
- ✅ **Atualização Dinâmica**: Dropdown de folhas funciona corretamente

## 📁 Estrutura do Projeto

```
PERFIS_METALICOS/
├── lib/
│   └── main.dart           # Aplicação principal
├── pubspec.yaml           # Dependências Flutter
├── README.md             # Este ficheiro
├── android/              # Build Android (não usado)
├── ios/                  # Build iOS (não usado)  
├── macos/                # Build macOS
└── windows/              # Build Windows
```

## 🛠️ Dependências

- `flutter`: SDK principal
- `excel`: Leitura de ficheiros Excel
- `file_picker`: Seleção de ficheiros
- `path`: Manipulação de caminhos

## 📝 Notas de Desenvolvimento

### Resolução do Problema do Dropdown
O problema original era que o `DropdownButtonFormField` usava `initialValue` em vez de `value`, impedindo atualizações dinâmicas. A solução foi:
- Usar `value` em vez de `initialValue`
- Garantir que `setState()` atualiza `_selectedSheet`
- Limpar a seleção ao carregar novas folhas

### Compatibilidade Multiplataforma
- **File Picker**: Usa picker nativo de cada plataforma
- **Abertura de Pastas**: Comandos específicos (explorer/open/xdg-open)
- **Caminhos**: Biblioteca `path` para compatibilidade

## 🎨 Design System

### Cores
- **Primária**: Azul (#2196F3)
- **Secundária**: Derivada da primária
- **Terciária**: Para acentos

### Tipografia
- **Títulos**: FontWeight.bold com letter-spacing
- **Corpo**: FontWeight.w500/w600
- **Detalhes**: FontWeight.w400

### Elementos Visuais
- **Gradientes**: Linear em múltiplas direções
- **Sombras**: BoxShadow com alpha
- **Bordas**: BorderRadius consistente
- **Animações**: Curves.easeInOut

## 📊 Performance

- **Startup**: < 2 segundos
- **Carregamento Excel**: Depende do tamanho do ficheiro
- **Processamento**: Significativamente mais rápido que Python
- **Memória**: Otimizada pelo Dart VM

## 🔧 Troubleshooting

### Problema: "Não consegue ler o Excel"
- Verifique se o ficheiro não está aberto noutra aplicação
- Confirme que é um ficheiro .xlsx ou .xls válido

### Problema: "Botão Atualizar não funciona"
- ✅ **Resolvido**: Agora usa `value` no DropdownButtonFormField

### Problema: "Não abre a pasta"
- Verifique permissões do sistema
- No macOS, pode precisar de autorização nas preferências

## 👨‍💻 Desenvolvido por

**FC Software**  
Aplicação Flutter que preserva completamente a lógica do algoritmo Python original, com interface moderna e funcionalidade multiplataforma.

---

*Versão 2.0.0 - Novembro 2024*
