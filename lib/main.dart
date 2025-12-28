import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

void main() {
  runApp(const AsciiDocEditorApp());
}

class AsciiDocEditorApp extends StatelessWidget {
  const AsciiDocEditorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AsciiDoc Editor',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const AsciiDocEditor(),
    );
  }
}

class AsciiDocEditor extends StatefulWidget {
  const AsciiDocEditor({super.key});

  @override
  State<AsciiDocEditor> createState() => _AsciiDocEditorState();
}

class _AsciiDocEditorState extends State<AsciiDocEditor> {
  final TextEditingController _controller = TextEditingController();
  String? _currentFilePath;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _newFile() {
    setState(() {
      _controller.clear();
      _currentFilePath = null;
    });
  }

  Future<void> _openFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['adoc', 'asciidoc', 'asc', 'ad', 'txt'],
    );

    if (result != null) {
      File file = File(result.files.single.path!);
      String content = await file.readAsString();
      setState(() {
        _controller.text = content;
        _currentFilePath = file.path;
      });
    }
  }

  Future<void> _saveFile() async {
    if (_currentFilePath == null) {
      await _saveAsFile();
    } else {
      File file = File(_currentFilePath!);
      await file.writeAsString(_controller.text);
    }
  }

  Future<void> _saveAsFile() async {
    String? outputFile = await FilePicker.platform.saveFile(
      dialogTitle: 'Save AsciiDoc File',
      fileName: 'document.adoc',
      type: FileType.custom,
      allowedExtensions: ['adoc', 'asciidoc', 'asc', 'ad', 'txt'],
    );

    if (outputFile != null) {
      File file = File(outputFile);
      await file.writeAsString(_controller.text);
      setState(() {
        _currentFilePath = outputFile;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_currentFilePath ?? 'AsciiDoc Editor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _newFile,
            tooltip: 'New File',
          ),
          IconButton(
            icon: const Icon(Icons.folder_open),
            onPressed: _openFile,
            tooltip: 'Open File',
          ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveFile,
            tooltip: 'Save',
          ),
          IconButton(
            icon: const Icon(Icons.save_as),
            onPressed: _saveAsFile,
            tooltip: 'Save As',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: TextField(
          controller: _controller,
          maxLines: null,
          expands: true,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Start editing your AsciiDoc file...',
          ),
          style: const TextStyle(fontFamily: 'monospace'),
        ),
      ),
    );
  }
}
