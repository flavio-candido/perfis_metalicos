import 'dart:convert';
import 'dart:io';

import 'package:excel/excel.dart' hide Border;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configurar janela para desktop
  if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
    // Melhorar performance visual
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    // Configurar UI overlay para desktop
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
      ),
    );
  }

  runApp(const ExcelToTxtApp());
}

// ====================== Constantes ======================
const String outputTxt = "exported_data.txt";

// ====================== Mapeamentos ======================
const Map<String, List<String>> candidates = {
  "MATERIAL": ["MATERIAL"],
  "PAINEL": ["PAINEL"],
  "PECA": ["PEÇA", "PECA"],
  "QTD": ["QTD", "QTDº", "QTD?"],
  "COMPR": ["COMPR.", "COMPRI.", "COMPR", "COMPRI"],
  "FURACAO": ["FURAÇÃO", "FURACAO", "FURAÇÃO.", "FURACAO."],
  "OBS": ["OBS", "OBS:"]
};

class ExcelToTxtApp extends StatelessWidget {
  const ExcelToTxtApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Perfis Metálicos — Excel → TXT',
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF2196F3),
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF2196F3),
        brightness: Brightness.dark,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  File? _excelFile;
  List<String> _sheets = [];
  String? _selectedSheet;
  String _status = 'Pronto para processar.';
  bool _isBusy = false;
  String? _lastOutputPath;
  late AnimationController _progressController;
  late Animation<double> _progressAnimation;

  // Delay para permitir que o efeito visual de clique (overlay) finalize antes da ação
  static const Duration _clickEffectDelay = Duration(milliseconds: 140);

  void _withClickDelay(void Function() action) {
    // Usa Future.microtask + delayed para garantir que o overlay pinta primeiro
    Future.delayed(_clickEffectDelay, action);
  }

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colorScheme.primary.withValues(alpha: 0.05),
                colorScheme.secondary.withValues(alpha: 0.05),
              ],
            ),
          ),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              child: const Icon(
                Icons.engineering_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Perfis Metálicos',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  'Excel → TXT Converter',
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurface.withValues(alpha: 0.7),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),

      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 800,
                  minHeight: constraints.maxHeight - 40, // Subtraindo padding
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                // Hero Section
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        colorScheme.primary.withValues(alpha: 0.08),
                        colorScheme.secondary.withValues(alpha: 0.08),
                        colorScheme.tertiary.withValues(alpha: 0.05),
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    ),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: colorScheme.outline.withValues(alpha: 0.1),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colorScheme.primary.withValues(alpha: 0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              colorScheme.primary,
                              colorScheme.secondary,
                            ],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: colorScheme.primary.withValues(alpha: 0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.engineering_rounded,
                          size: 30,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Transforma ficheiros Excel no formato TXT específico dos perfis metálicos.\nProcessamento rápido e preciso com algoritmo otimizado.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.8),
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Main Card
                Card(
                  elevation: 2,
                  shadowColor: colorScheme.shadow.withValues(alpha: 0.1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // File Picker Section
                        Text(
                          'Seleção de Ficheiro',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildFilePickerRow(),
                        const SizedBox(height: 20),

                        // Sheet Selector (só aparece se houver arquivo)
                        if (_excelFile != null) ...[
                          Text(
                            'Folha',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  initialValue: _selectedSheet,
                                  decoration: InputDecoration(
                                    hintText: 'Selecione a folha',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                  ),
                                  items: _sheets.map(
                                    (s) => DropdownMenuItem(
                                      value: s,
                                      child: Text(s),
                                    ),
                                  ).toList(),
                                  onChanged: _isBusy
                                      ? null
                                      : (v) => setState(() {
                                            _selectedSheet = v;
                                          }),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                decoration: BoxDecoration(
                                  gradient: (_excelFile != null && !_isBusy)
                                      ? LinearGradient(
                                          colors: [
                                            colorScheme.primary,
                                            colorScheme.secondary,
                                          ],
                                        )
                                      : null,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: (_excelFile != null && !_isBusy)
                                      ? [
                                          BoxShadow(
                                            color: colorScheme.primary.withValues(alpha: 0.3),
                                            blurRadius: 6,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: FilledButton.icon(
                                  onPressed: (_excelFile != null && !_isBusy)
                                      ? () => _withClickDelay(_refreshSheets)
                                      : null,
                                  icon: const Icon(Icons.refresh_rounded, size: 18),
                                  label: const Text(
                                    'Atualizar Folhas',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  style: ButtonStyle(
                                    backgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
                                      if (_excelFile == null || _isBusy) return null; // Cor padrão quando disabled
                                      return Colors.transparent; // Sempre transparente quando enabled
                                    }),
                                    foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
                                      if (_excelFile == null || _isBusy) return null; // Cor padrão quando disabled
                                      return const Color(0xFF1A1A1A); // Sempre cor escura quando enabled
                                    }),
                                    overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
                                      if (states.contains(WidgetState.pressed)) {
                                        return Colors.white.withValues(alpha: 0.20); // Efeito de clique
                                      }
                                      return Colors.transparent; // Sem hover
                                    }),
                                    surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
                                    shadowColor: const WidgetStatePropertyAll(Colors.transparent),
                                    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
                                    shape: WidgetStatePropertyAll(
                                      RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 24),

                        // Action Buttons
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: (_excelFile != null && _selectedSheet != null && !_isBusy)
                                      ? LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            colorScheme.primary,
                                            colorScheme.secondary,
                                          ],
                                        )
                                      : null,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: (_excelFile != null && _selectedSheet != null && !_isBusy)
                                      ? [
                                          BoxShadow(
                                            color: colorScheme.primary.withValues(alpha: 0.3),
                                            blurRadius: 8,
                                            offset: const Offset(0, 4),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: FilledButton.icon(
                                  onPressed: (_excelFile != null && _selectedSheet != null && !_isBusy)
                                      ? () => _withClickDelay(_exportTxt)
                                      : null,
                                  icon: const Icon(Icons.rocket_launch_rounded, size: 20),
                                  label: const Text(
                                    'Exportar TXT',
                                    style: TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  style: ButtonStyle(
                                    backgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
                                      if (_excelFile == null || _selectedSheet == null || _isBusy) return null;
                                      return Colors.transparent; // Sempre transparente quando enabled
                                    }),
                                    foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
                                      if (_excelFile == null || _selectedSheet == null || _isBusy) return null;
                                      return const Color(0xFF1A1A1A); // Sempre cor escura quando enabled
                                    }),
                                    overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
                                      if (states.contains(WidgetState.pressed)) {
                                        return Colors.white.withValues(alpha: 0.20); // Efeito de clique
                                      }
                                      return Colors.transparent; // Sem hover
                                    }),
                                    surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
                                    shadowColor: const WidgetStatePropertyAll(Colors.transparent),
                                    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 18)),
                                    shape: WidgetStatePropertyAll(
                                      RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Container(
                              decoration: BoxDecoration(
                                gradient: (_lastOutputPath != null && !_isBusy)
                                    ? LinearGradient(
                                        colors: [
                                          colorScheme.tertiary,
                                          colorScheme.tertiary.withValues(alpha: 0.8),
                                        ],
                                      )
                                    : null,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: (_lastOutputPath != null && !_isBusy)
                                    ? [
                                        BoxShadow(
                                          color: colorScheme.tertiary.withValues(alpha: 0.3),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: FilledButton.icon(
                                onPressed: (_lastOutputPath != null && !_isBusy)
                                    ? () => _withClickDelay(_openOutputFolder)
                                    : null,
                                icon: const Icon(Icons.folder_open_rounded, size: 18),
                                label: const Text(
                                  'Abrir Pasta',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                                style: ButtonStyle(
                                  backgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
                                    if (_lastOutputPath == null || _isBusy) return null;
                                    return Colors.transparent; // Sempre transparente quando enabled
                                  }),
                                  foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
                                    if (_lastOutputPath == null || _isBusy) return null;
                                    return const Color(0xFF1A1A1A); // Sempre cor escura quando enabled
                                  }),
                                  overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
                                    if (states.contains(WidgetState.pressed)) {
                                      return Colors.white.withValues(alpha: 0.20); // Efeito de clique
                                    }
                                    return Colors.transparent; // Sem hover
                                  }),
                                  surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
                                  shadowColor: const WidgetStatePropertyAll(Colors.transparent),
                                  padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16, vertical: 18)),
                                  shape: WidgetStatePropertyAll(
                                    RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Progress and Status
                        if (_isBusy)
                          Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      colorScheme.primary.withValues(alpha: 0.1),
                                      colorScheme.secondary.withValues(alpha: 0.1),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: colorScheme.primary.withValues(alpha: 0.2),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: colorScheme.primary,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor: AlwaysStoppedAnimation<Color>(
                                                Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            'Processando...',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              color: colorScheme.primary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    AnimatedBuilder(
                                      animation: _progressAnimation,
                                      builder: (context, child) {
                                        return LinearProgressIndicator(
                                          value: _progressAnimation.value,
                                          backgroundColor: colorScheme.surfaceContainerHighest,
                                          valueColor: AlwaysStoppedAnimation<Color>(
                                            colorScheme.primary,
                                          ),
                                          borderRadius: BorderRadius.circular(6),
                                          minHeight: 6,
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],
                          ),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _getStatusColor(colorScheme).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _getStatusColor(colorScheme).withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _getStatusIcon(),
                                color: _getStatusColor(colorScheme),
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _status,
                                  style: TextStyle(
                                    color: _getStatusColor(colorScheme),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Footer
                Center(
                  child: Text(
                    'Desenvolvido por FC Software • ${DateTime.now().year}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilePickerRow() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
            colorScheme.surfaceContainerHigh.withValues(alpha: 0.3),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colorScheme.primary.withValues(alpha: 0.8),
                  colorScheme.secondary.withValues(alpha: 0.6),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _excelFile != null ? Icons.description_rounded : Icons.upload_file_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _excelFile != null
                      ? path.basename(_excelFile!.path)
                      : 'Nenhum ficheiro selecionado',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: _excelFile != null ? colorScheme.onSurface : colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 4),
                if (_excelFile != null)
                  Text(
                    _excelFile!.path,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  )
                else
                  Text(
                    'Clique para selecionar um arquivo Excel (.xlsx/.xls)',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.5),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  gradient: !_isBusy
                      ? LinearGradient(
                          colors: [
                            colorScheme.primary,
                            colorScheme.secondary,
                          ],
                        )
                      : null,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: !_isBusy
                      ? [
                          BoxShadow(
                            color: colorScheme.primary.withValues(alpha: 0.3),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: FilledButton.icon(
                  onPressed: _isBusy ? null : () => _withClickDelay(_pickExcel),
                  icon: const Icon(Icons.upload_file_rounded, size: 18),
                  label: const Text(
                    'Selecionar',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
                      if (_isBusy) return null; // Cor padrão quando disabled
                      return Colors.transparent; // Sempre transparente quando enabled
                    }),
                    foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
                      if (_isBusy) return null; // Cor padrão quando disabled
                      return const Color(0xFF1A1A1A); // Sempre cor escura quando enabled
                    }),
                    overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
                      if (states.contains(WidgetState.pressed)) {
                        return Colors.white.withValues(alpha: 0.20); // Efeito de clique
                      }
                      return Colors.transparent; // Sem hover
                    }),
                    surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
                    shadowColor: const WidgetStatePropertyAll(Colors.transparent),
                    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ),
              if (_excelFile != null) ...[
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    color: colorScheme.errorContainer.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: IconButton(
                    onPressed: _isBusy ? null : _clearExcel,
                    icon: Icon(
                      Icons.clear_rounded,
                      color: colorScheme.onErrorContainer,
                      size: 20,
                    ),
                    tooltip: 'Limpar arquivo',
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(ColorScheme colorScheme) {
    if (_status.startsWith('Erro')) return colorScheme.error;
    if (_status.startsWith('Concluído')) return Colors.green;
    if (_isBusy) return colorScheme.primary;
    return colorScheme.onSurface;
  }

  IconData _getStatusIcon() {
    if (_status.startsWith('Erro')) return Icons.error_outline;
    if (_status.startsWith('Concluído')) return Icons.check_circle_outline;
    if (_isBusy) return Icons.hourglass_empty;
    return Icons.info_outline;
  }

  // === ACTIONS ===

  Future<void> _pickExcel() async {
    if (_isBusy) return;

    try {
      setState(() => _status = 'A abrir seletor de ficheiros…');

      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
        allowMultiple: false,
        withData: false,
        withReadStream: false,
      );


      if (result == null || result.files.isEmpty) {
        setState(() => _status = 'Seleção cancelada.');
        return;
      }

      final platformFile = result.files.single;
      final filePath = platformFile.path;

      if (filePath == null || filePath.isEmpty) {
        setState(() => _status = 'Erro: Caminho do ficheiro inválido.');
        return;
      }

      final file = File(filePath);
      if (!await file.exists()) {
        setState(() => _status = 'Erro: Ficheiro não encontrado.');
        return;
      }

      // Verificar se é um arquivo Excel válido
      final extension = path.extension(filePath).toLowerCase();
      if (!['xlsx', 'xls'].contains(extension.replaceAll('.', ''))) {
        setState(() => _status = 'Erro: Apenas ficheiros .xlsx e .xls são suportados.');
        return;
      }

      setState(() {
        _excelFile = file;
        _sheets = [];
        _selectedSheet = null;
        _lastOutputPath = null;
        _status = 'Ficheiro selecionado: ${path.basename(file.path)}';
      });

      // Carregar folhas automaticamente
      await _refreshSheets();

    } catch (e) {
      setState(() => _status = 'Erro ao selecionar ficheiro: $e');
    }
  }

  void _clearExcel() {
    if (_isBusy) return;
    setState(() {
      _excelFile = null;
      _sheets = [];
      _selectedSheet = null;
      _lastOutputPath = null;
      _status = 'Pronto para processar.';
    });
  }

  Future<void> _refreshSheets() async {
    if (_excelFile == null || _isBusy) return;

    setState(() {
      _isBusy = true;
      _status = 'A ler folhas do Excel…';
      _sheets = [];
      _selectedSheet = null;
    });

    _progressController.forward();

    try {
      final sheets = await ExcelProcessor.listSheets(_excelFile!);
      setState(() {
        _sheets = sheets;
        // Pré-selecionar automaticamente a primeira folha
        _selectedSheet = sheets.isNotEmpty ? sheets.first : null;
        _status = sheets.isEmpty
            ? 'Sem folhas detectadas.'
            : 'Folhas carregadas: ${sheets.length} • "${sheets.isNotEmpty ? sheets.first : ""}" selecionada';
      });
    } catch (e) {
      setState(() {
        _status = 'Erro ao ler folhas: $e';
      });
    } finally {
      setState(() {
        _isBusy = false;
      });
      _progressController.reverse();
    }
  }

  Future<void> _exportTxt() async {
    if (_excelFile == null || _isBusy) return;

    setState(() {
      _isBusy = true;
      _status = 'A processar Excel…';
      _lastOutputPath = null;
    });

    _progressController.forward();

    try {
      print('DEBUG: Iniciando exportação TXT');
      print('DEBUG: Arquivo Excel: ${_excelFile!.path}');
      print('DEBUG: Folha selecionada: $_selectedSheet');

      // Usar Future.wait para garantir tempo mínimo de 2 segundos
      final results = await Future.wait([
        ExcelProcessor.generateTxtFromExcel(_excelFile!, _selectedSheet),
        Future.delayed(const Duration(seconds: 2)), // Tempo mínimo
      ]);

      final outputPath = results[0] as String;

      print('DEBUG: TXT gerado com sucesso em: $outputPath');

      setState(() {
        _lastOutputPath = outputPath;
        _status = 'Concluído — TXT gerado em ${path.basename(outputPath)}';
      });
    } catch (e, stackTrace) {
      print('DEBUG: ERRO AO EXPORTAR TXT:');
      print('DEBUG: Erro: $e');
      print('DEBUG: StackTrace: $stackTrace');
      print('DEBUG: Tipo do erro: ${e.runtimeType}');

      setState(() {
        _status = 'Erro ao processar: $e';
      });

      // Debug já impresso na consola, não precisamos do snackbar
    } finally {
      setState(() {
        _isBusy = false;
      });
      _progressController.reverse();
    }
  }

  Future<void> _openOutputFolder() async {
    final outputPath = _lastOutputPath;
    if (outputPath == null) return;

    final directory = Directory(path.dirname(outputPath));
    if (!await directory.exists()) return;

    try {
      if (Platform.isWindows) {
        await Process.run('explorer', [directory.path]);
      } else if (Platform.isMacOS) {
        await Process.run('open', [directory.path]);
      } else if (Platform.isLinux) {
        await Process.run('xdg-open', [directory.path]);
      }
    } catch (e) {
      // Error já é mostrado no status, não precisa snackbar
    }
  }


}

// ====================== PROCESSADOR EXCEL ======================
class ExcelProcessor {
  static Future<List<String>> listSheets(File excelFile) async {
    try {
      final bytes = await excelFile.readAsBytes();
      final excel = Excel.decodeBytes(bytes);
      return excel.sheets.keys.toList();
    } catch (e) {
      throw Exception('Erro ao ler folhas do Excel: $e');
    }
  }

  static Future<String> generateTxtFromExcel(File excelFile, String? sheetName) async {
    try {
      final bytes = await excelFile.readAsBytes();
      final excel = Excel.decodeBytes(bytes);

      // Obter o nome do requerente
      final requester = _getRequesterNameFromExcel(excel, sheetName);

      // Selecionar a folha
      Sheet? sheet;
      if (sheetName != null && excel.sheets.containsKey(sheetName)) {
        sheet = excel.sheets[sheetName];
      } else {
        // Usar a primeira folha disponível
        sheet = excel.sheets.values.first;
      }

      if (sheet == null) {
        throw Exception('Nenhuma folha encontrada no Excel');
      }

      // Detectar linha de cabeçalho
      final headerRowIdx = _getHeaderRowIdx(sheet);
      final headers = <String>[];
      final dataRows = <List<Data?>>[];

      if (headerRowIdx != null) {
        // Extrair cabeçalhos
        final headerRow = sheet.rows[headerRowIdx];
        for (final cell in headerRow) {
          headers.add(cell?.value?.toString().trim() ?? '');
        }

        // Extrair dados (linhas após o cabeçalho)
        for (int i = headerRowIdx + 1; i < sheet.rows.length; i++) {
          dataRows.add(sheet.rows[i]);
        }
      } else {
        // Assumir primeira linha como cabeçalho
        if (sheet.rows.isNotEmpty) {
          final headerRow = sheet.rows[0];
          for (final cell in headerRow) {
            headers.add(cell?.value?.toString().trim() ?? '');
          }

          for (int i = 1; i < sheet.rows.length; i++) {
            dataRows.add(sheet.rows[i]);
          }
        }
      }

      // Mapear colunas
      final colMap = <String, int>{};
      for (int i = 0; i < headers.length; i++) {
        final header = headers[i].toUpperCase();
        if (header.isNotEmpty) {
          colMap[header] = i;
        }
      }

      final mapped = <String, int?>{};
      for (final entry in candidates.entries) {
        mapped[entry.key] = _findCol(entry.value, colMap);
      }

      // Detectar colunas de furação adjacentes
      final furCols = _detectFurCols(headers, mapped['FURACAO']);

      // Colunas para verificar linha vazia
      final colsCheck = [
        mapped['MATERIAL'],
        mapped['PAINEL'],
        mapped['PECA'],
        mapped['QTD'],
        mapped['COMPR'],
        mapped['OBS'],
        ...furCols,
      ].where((col) => col != null).cast<int>().toList();

      // Processar linhas
      final outLines = <String>[];
      int blockCounter = 1;
      bool firstBlock = true;
      int consecutiveEmpty = 0;

      for (final row in dataRows) {
        // Verificar se linha contém "TOTAL"
        if (_rowHasTotal(row)) {
          break;
        }

        // Verificar se linha está vazia
        if (_isRowEmptyGeneric(row, colsCheck)) {
          consecutiveEmpty++;
          if (consecutiveEmpty >= 2) {
            break;
          }
          continue;
        }
        consecutiveEmpty = 0;

        // P - linha do requerente
        outLines.add(requester.isNotEmpty ? 'P,#,$requester' : 'P,#,');

        // J - apenas no primeiro bloco
        if (firstBlock) {
          outLines.add('J,File,,,,');
          firstBlock = false;
        }

        // O - furação
        final furValues = <String>[];

        // 1) Colunas adjacentes de furação
        for (final furCol in furCols) {
          final val = _safeGet(row, furCol);
          if (val.isEmpty) continue;

          // Ignorar se contém letras
          if (RegExp(r'[A-Za-zÀ-ÖØ-öø-ÿ]').hasMatch(val.toLowerCase())) {
            continue;
          }

          // Extrair números
          final nums = RegExp(r'\d+').allMatches(val);
          for (final match in nums) {
            final num = match.group(0)!;
            if (num != '0' && !furValues.contains(num)) {
              furValues.add(num);
            }
          }
        }

        // 2) Coluna base de furação
        final baseFur = mapped['FURACAO'];
        final baseTxt = baseFur != null ? _safeGet(row, baseFur) : '';
        final parsedFur = _parseFuracaoField(baseTxt);
        for (final v in parsedFur) {
          if (v != '0' && !furValues.contains(v)) {
            furValues.add(v);
          }
        }

        // Limitar a 4 valores
        final limitedFur = furValues.take(4).toList();
        for (final fval in limitedFur) {
          outLines.add('O,3,$fval,');
        }

        // B - linha principal
        final qtdToken = _normalizeNumberToken(_safeGet(row, mapped['QTD']));
        final comprToken = _normalizeNumberToken(_safeGet(row, mapped['COMPR']));
        final painel = _safeGet(row, mapped['PAINEL']);
        final peca = _safeGet(row, mapped['PECA']);
        final painelPeca = '$painel $peca'.trim();

        outLines.add('B,$blockCounter,$qtdToken,$comprToken,#,$painelPeca');
        blockCounter++;
      }

      // Salvar arquivo TXT - usar file picker para contornar sandbox
      print('DEBUG: Preparando conteúdo TXT...');
      print('DEBUG: Conteúdo tem ${outLines.length} linhas');

      final txtContent = outLines.join('\n');

      // No macOS com sandbox, vamos salvar na pasta Documents do aplicativo
      // que sempre tem permissão de escrita
      try {
        final documentsDir = await getApplicationDocumentsDirectory();
        final outputPath = path.join(documentsDir.path, outputTxt);
        final outputFile = File(outputPath);

        print('DEBUG: Salvando TXT em pasta Documents: $outputPath');

        await outputFile.writeAsString(txtContent, encoding: utf8);
        print('DEBUG: TXT salvo com sucesso na pasta Documents!');

        return outputFile.path;
      } catch (e) {
        print('DEBUG: ERRO AO SALVAR TXT: $e');
        rethrow;
      }
    } catch (e) {
      throw Exception('Erro ao processar Excel: $e');
    }
  }

  // ====================== UTILITÁRIOS ======================

  static String _getRequesterNameFromExcel(Excel excel, String? sheetName) {
    try {
      Sheet? sheet;
      if (sheetName != null && excel.sheets.containsKey(sheetName)) {
        sheet = excel.sheets[sheetName];
      } else {
        sheet = excel.sheets.values.first;
      }

      if (sheet == null) return '';

      for (final row in sheet.rows) {
        for (int i = 0; i < row.length; i++) {
          final cell = row[i];
          final val = cell?.value?.toString() ?? '';

          if (val.toUpperCase().contains('REQUERENTE')) {
            // Procurar célula à direita
            if (i + 1 < row.length) {
              final rightCell = row[i + 1];
              return rightCell?.value?.toString().trim() ?? '';
            }
          }
        }
      }
      return '';
    } catch (e) {
      return '';
    }
  }

  static String _normalizeNumberToken(String token) {
    if (token.isEmpty) return '';

    try {
      final num = double.parse(token);
      if (num == num.roundToDouble()) {
        return num.round().toString();
      }
      return num.toString();
    } catch (e) {
      return token;
    }
  }

  static String _safeGet(List<Data?> row, int? colIndex) {
    if (colIndex == null || colIndex >= row.length) return '';
    final cell = row[colIndex];
    return cell?.value?.toString().trim() ?? '';
  }

  static List<String> _parseFuracaoField(String furacaoRaw) {
    if (furacaoRaw.isEmpty) return [];

    final s = furacaoRaw.trim();
    final sLow = s.toLowerCase();

    // Verificar "sem furação"
    if (sLow.contains('sem') &&
        (sLow.contains('fura') || sLow.contains('furacao') || sLow.contains('furação'))) {
      return [];
    }

    // Verificar se contém letras
    if (RegExp(r'[A-Za-zÀ-ÖØ-öø-ÿ]').hasMatch(s)) {
      return [];
    }

    // Substituir separadores e extrair números
    final normalized = s.replaceAll('/', ',').replaceAll(';', ',');
    final parts = normalized.split(',').map((p) => p.trim()).where((p) => p.isNotEmpty);

    final out = <String>[];
    for (final p in parts) {
      final match = RegExp(r'(\d+)').firstMatch(p);
      if (match != null) {
        final num = match.group(1)!;
        if (num != '0') {
          out.add(num);
        }
      }
      if (out.length >= 4) break;
    }
    return out;
  }

  static bool _isRowEmptyGeneric(List<Data?> row, List<int> colsCheck) {
    for (final col in colsCheck) {
      final val = _safeGet(row, col);
      if (val.isNotEmpty) return false;
    }
    return true;
  }

  static int? _getHeaderRowIdx(Sheet sheet) {
    final wanted = ['MATERIAL', 'PAINEL', 'PEÇA', 'PECA'];

    for (int i = 0; i < sheet.rows.length; i++) {
      final row = sheet.rows[i];
      final rowVals = row.map((cell) =>
        cell?.value?.toString().trim().toUpperCase() ?? ''
      ).toList();

      int hits = 0;
      for (final cellVal in rowVals) {
        for (final w in wanted) {
          if (cellVal.contains(w)) {
            hits++;
            break;
          }
        }
      }

      if (hits >= 2) {
        return i;
      }
    }
    return null;
  }

  static List<int> _detectFurCols(List<String> headers, int? baseFur) {
    final furCols = <int>[];

    if (baseFur != null) {
      furCols.add(baseFur);

      // Procurar colunas adjacentes à direita
      for (int j = baseFur + 1; j < headers.length; j++) {
        final hdr = headers[j].trim().toUpperCase();

        if (hdr.isEmpty ||
            hdr.contains('UNNAMED') ||
            hdr == 'NAN' ||
            hdr == 'NONE' ||
            hdr.contains('FURA')) {
          furCols.add(j);
        } else {
          break;
        }

        if (furCols.length >= 4) break;
      }
    }

    return furCols;
  }

  static int? _findCol(List<String> possibleList, Map<String, int> colMap) {
    for (final candidate in possibleList) {
      final upper = candidate.toUpperCase();
      if (colMap.containsKey(upper)) {
        return colMap[upper];
      }
    }
    return null;
  }

  static bool _rowHasTotal(List<Data?> row) {
    for (final cell in row) {
      final val = cell?.value?.toString() ?? '';
      if (val.toUpperCase().contains('TOTAL')) {
        return true;
      }
    }
    return false;
  }
}
