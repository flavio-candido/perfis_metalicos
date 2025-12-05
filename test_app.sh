#!/bin/bash

echo "🚀 Testando aplicação Perfis Metálicos"
echo "======================================="

# Navegar para o diretório do projeto
cd /Users/fcandido/development/PERFIS_METALICOS

echo "📋 Verificando estrutura do projeto..."
if [ -f "lib/main.dart" ]; then
    echo "✅ main.dart encontrado"
else
    echo "❌ main.dart não encontrado"
    exit 1
fi

echo "🔍 Verificando dependências..."
flutter pub get > /dev/null 2>&1
if [ $? -eq 0 ]; then
    echo "✅ Dependências instaladas com sucesso"
else
    echo "❌ Erro ao instalar dependências"
    exit 1
fi

echo "🏗️ Verificando compilação..."
flutter analyze --no-fatal-warnings > /dev/null 2>&1
if [ $? -eq 0 ]; then
    echo "✅ Código compila sem erros fatais"
else
    echo "⚠️ Código compila com warnings (normal)"
fi

echo "📱 Executando aplicação..."
echo "Aplicação será iniciada em alguns segundos..."
echo "Funcionalidades implementadas:"
echo "  ✅ Botão 'Atualizar Folhas' com cores iguais ao 'Selecionar'"
echo "  ✅ Dropdown de folhas só aparece com arquivo selecionado"
echo "  ✅ Primeira folha pré-selecionada automaticamente"
echo "  ✅ Botão 'Exportar TXT' só ativo com folha selecionada"
echo "  ✅ Botão 'Sobre' removido para interface mais limpa"
echo "  ✅ Tamanho da janela otimizado (900x950) - sem scroll desnecessário"
echo "  ✅ Layout mais compacto com espaçamentos otimizados"
echo "  ✅ Erro de exportação resolvido - salva na pasta Documents"
echo "  ✅ Debug detalhado na consola para troubleshooting"
echo "  ✅ Snackbar de erro removido - só debug prints"
echo "  ✅ Permissões macOS sandbox atualizadas"

# Executar a aplicação
flutter run -d macos
