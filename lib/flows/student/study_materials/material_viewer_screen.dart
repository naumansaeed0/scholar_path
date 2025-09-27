import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:video_player/video_player.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:scholar_path/models/material_model.dart';

@RoutePage()
class MaterialViewerScreen extends StatefulWidget {
  final MaterialModel file;

  const MaterialViewerScreen({super.key, required this.file});

  @override
  State<MaterialViewerScreen> createState() => _MaterialViewerScreenState();
}

class _MaterialViewerScreenState extends State<MaterialViewerScreen> {
  VideoPlayerController? _videoController;
  bool isLoading = true;

  String get fileExtension => (widget.file.fileUrl ?? '').split('.').last.toLowerCase();

  @override
  void initState() {
    super.initState();

    if (fileExtension == 'mp4' || fileExtension == 'mov') {
      _videoController = VideoPlayerController.network(widget.file.fileUrl ?? '')
        ..initialize().then((_) {
          setState(() {
            isLoading = false;
          });
        });
    } else if (fileExtension == 'pdf') {
      // PDF files handled by flutter_pdfview
      setState(() => isLoading = false);
    } else {
      // Web files (Word, Docs, etc.) handled by WebView
      setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget content;

    if (fileExtension == 'pdf') {
      content = PDFView(filePath: widget.file.fileUrl ?? '');
    } else if (_videoController != null) {
      content = AspectRatio(
        aspectRatio: _videoController!.value.aspectRatio,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            VideoPlayer(_videoController!),
            VideoProgressIndicator(_videoController!, allowScrubbing: true),
            Center(
              child: IconButton(
                icon: Icon(
                  _videoController!.value.isPlaying ? Icons.pause : Icons.play_arrow,
                  size: 50,
                  color: Colors.white,
                ),
                onPressed: () {
                  setState(() {
                    _videoController!.value.isPlaying
                        ? _videoController!.pause()
                        : _videoController!.play();
                  });
                },
              ),
            ),
          ],
        ),
      );
    } else {
      // Fallback to WebView for Word, Docs, etc.
      final previewUrl = 'https://docs.google.com/gview?url=${widget.file.fileUrl ?? ''}&embedded=true';
      final controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..loadRequest(Uri.parse(previewUrl));
      content = WebViewWidget(controller: controller);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.file.title),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : content,
    );
  }
}
