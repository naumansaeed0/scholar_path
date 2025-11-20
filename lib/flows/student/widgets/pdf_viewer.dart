// lib/flows/student/common_widgets/pdf_viewer.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';

import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class PDFViewer extends StatefulWidget {
  final String filePath;

  const PDFViewer({super.key, required this.filePath});

  @override
  State<PDFViewer> createState() => _PDFViewerState();
}

class _PDFViewerState extends State<PDFViewer> {
  late Future<String> _localPathFuture;
  String? _localPath;
  int? pages;
  int? currentPage;
  bool isReady = false;
  String errorMessage = '';
  PDFViewController? _pdfViewController;

  @override
  void initState() {
    super.initState();
    _localPathFuture = _getLocalPath();
  }

  Future<String> _getLocalPath() async {
    if (widget.filePath.startsWith('http')) {
      return await _downloadFile(widget.filePath);
    } else {
      return widget.filePath;
    }
  }

  Future<String> _downloadFile(String url) async {
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final tempDir = await getTemporaryDirectory();
        final fileName = url.split('/').last;
        final file = File('${tempDir.path}/$fileName');
        await file.writeAsBytes(response.bodyBytes);
        return file.path;
      } else {
        throw Exception('Failed to download PDF (Status code: ${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error downloading PDF: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        title: Text(widget.filePath.split('/').last),
        actions: <Widget>[
          if (isReady && pages != null && pages! > 0)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text('${currentPage! + 1}/$pages', style: theme.textTheme.bodyMedium),
              ),
            ),
        ],
      ),
      body: FutureBuilder<String>(
        future: _localPathFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            // --- FIX: Removed 'message' parameter ---
            return const LoadingIndicator();
          } else if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.screenPadding),
                child: Text(
                  'Error: ${snapshot.error}',
                  style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.error),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          } else if (snapshot.hasData) {
            _localPath = snapshot.data!;
            return Stack(
              children: [
                PDFView(
                  filePath: _localPath,
                  // ... (all other PDFView properties) ...
                  onRender: (pagesCount) {
                    if (mounted) setState(() { pages = pagesCount; isReady = true; });
                  },
                  onError: (error) {
                    if (mounted) setState(() => errorMessage = error.toString());
                    _showErrorSnackBar("Failed to load PDF: $error");
                  },
                  onPageError: (page, error) {
                    if (mounted) setState(() => errorMessage = 'Error on page $page: $error');
                    _showErrorSnackBar("Error on page $page: $error");
                  },
                  onViewCreated: (PDFViewController pdfViewController) {
                    if (mounted) _pdfViewController = pdfViewController;
                  },
                  onPageChanged: (int? page, int? total) {
                    if (mounted && page != null) setState(() => currentPage = page);
                  },
                ),
                if (errorMessage.isNotEmpty && isReady)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppConstants.screenPadding),
                      child: Text(
                        'Error: $errorMessage',
                        style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.error),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                if (!isReady && errorMessage.isEmpty)
                // --- FIX: Removed 'message' parameter ---
                  const LoadingIndicator(),
              ],
            );
          } else {
            return const Center(child: Text('Could not load PDF path.'));
          }
        },
      ),
      floatingActionButton: isReady && pages != null && pages! > 1 ? FloatingActionButton.small(
        onPressed: () async {
          if (_pdfViewController != null && currentPage != null) {
            final nextPage = currentPage! + 1;
            if (nextPage < pages!) {
              await _pdfViewController!.setPage(nextPage);
            } else {
              await _pdfViewController!.setPage(0);
            }
          }
        },
        child: const Icon(Icons.arrow_forward),
      ) : null,
    );
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }
}