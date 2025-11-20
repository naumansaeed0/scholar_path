// lib/flows/student/materials/material_viewer_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/flows/student/widgets/pdf_viewer.dart'; // Use refactored PDF widget
import 'package:scholar_path/flows/student/widgets/video_player_widget.dart'; // Use refactored Video widget
import 'package:scholar_path/models/material_model.dart';

@RoutePage()
class MaterialViewerScreen extends StatefulWidget {
  final MaterialModel file;

  const MaterialViewerScreen({super.key, required this.file});

  @override
  State<MaterialViewerScreen> createState() => _MaterialViewerScreenState();
}

class _MaterialViewerScreenState extends State<MaterialViewerScreen> {
  WebViewController? _webViewController;
  bool _isWebViewLoading = true;

  String get fileExtension {
    final url = widget.file.fileUrl ?? '';
    // Handle potential query parameters in URL
    final uri = Uri.parse(url);
    return uri.path.split('.').last.toLowerCase();
  }

  @override
  void initState() {
    super.initState();
    // Initialize WebView controller only if needed
    if (!_isPdf && !_isVideo) {
      _initializeWebView();
    }
  }

  bool get _isPdf => fileExtension == 'pdf';
  bool get _isVideo => fileExtension == 'mp4' || fileExtension == 'mov';
  bool get _isWebView => !_isPdf && !_isVideo;

  void _initializeWebView() {
    // Fallback to Google Docs viewer for Word, Docs, etc.
    final previewUrl = 'https://docs.google.com/gview?url=${widget.file.fileUrl ?? ''}&embedded=true';

    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white) // Set background
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (String url) {
            if (mounted) setState(() => _isWebViewLoading = false);
          },
          onWebResourceError: (WebResourceError error) {
            if (mounted) setState(() => _isWebViewLoading = false);
            // Optionally show an error message
          },
        ),
      )
      ..loadRequest(Uri.parse(previewUrl));
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.file.title),
        centerTitle: true,
        // Style from theme
      ),
      body: _buildContentView(theme),
    );
  }

  Widget _buildContentView(ThemeData theme) {
    if (_isPdf) {
      // Use our refactored PDFViewer widget
      return PDFViewer(filePath: widget.file.fileUrl ?? '');
    }

    if (_isVideo) {
      // Use our refactored VideoPlayerWidget
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.smallSpacing),
          child: VideoPlayerWidget(videoUrl: widget.file.fileUrl ?? ''),
        ),
      );
    }

    // Fallback for other types (Word, etc.)
    if (_webViewController != null) {
      return Stack(
        children: [
          WebViewWidget(controller: _webViewController!),
          if (_isWebViewLoading)
            const LoadingIndicator()
        ],
      );
    }

    // Fallback error state
    return Center(
      child: Text(
        'Unsupported file type: $fileExtension',
        style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.error),
      ),
    );
  }
}