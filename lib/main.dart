import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Trash Detection App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: TrashDetectionPage(),
    );
  }
}

class TrashDetectionPage extends StatefulWidget {
  @override
  _TrashDetectionPageState createState() => _TrashDetectionPageState();
}

class _TrashDetectionPageState extends State<TrashDetectionPage> {
  late final WebViewController _controller;
  bool _isLoading = true;

  final String spaceUrl = "https://huggingface.co/spaces/bzafra/melanoma";
  //"https://baota369-exe-garbage-classify-space.hf.space";

  @override
  void initState() {
    super.initState();

    // Initialize WebView controller
    _controller =
        WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setBackgroundColor(const Color(0x00000000))
          ..setNavigationDelegate(
            NavigationDelegate(
              onProgress: (int progress) {
                // Update loading bar
                if (progress == 100) {
                  setState(() {
                    _isLoading = false;
                  });
                }
              },
              onPageStarted: (String url) {
                setState(() {
                  _isLoading = true;
                });
              },
              onPageFinished: (String url) {
                setState(() {
                  _isLoading = false;
                });
              },
              onWebResourceError: (WebResourceError error) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error loading page: ${error.description}'),
                  ),
                );
              },
            ),
          )
          ..loadRequest(Uri.parse(spaceUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Trash Classification'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              _controller.reload();
            },
            tooltip: 'Refresh',
          ),
          IconButton(
            icon: Icon(Icons.info_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder:
                    (context) => AlertDialog(
                      title: Text('How to Use'),
                      content: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Instructions:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            SizedBox(height: 10),
                            Text('1. Wait for the page to load'),
                            SizedBox(height: 8),
                            Text(
                              '2. Click the upload area or "Click to Upload"',
                            ),
                            SizedBox(height: 8),
                            Text('3. Take a photo or select from gallery'),
                            SizedBox(height: 8),
                            Text('4. Wait for the classification result'),
                            SizedBox(height: 8),
                            Text(
                              '5. View whether your trash is recyclable or organic',
                            ),
                          ],
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text('Got it!'),
                        ),
                      ],
                    ),
              );
            },
            tooltip: 'Help',
          ),
        ],
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Loading Hugging Face Space...',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'back',
            mini: true,
            onPressed: () async {
              if (await _controller.canGoBack()) {
                _controller.goBack();
              }
            },
            child: Icon(Icons.arrow_back),
            tooltip: 'Go Back',
          ),
          SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'forward',
            mini: true,
            onPressed: () async {
              if (await _controller.canGoForward()) {
                _controller.goForward();
              }
            },
            child: Icon(Icons.arrow_forward),
            tooltip: 'Go Forward',
          ),
        ],
      ),
    );
  }
}
