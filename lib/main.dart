// ignore_for_file: use_build_context_synchronously

import 'package:cherry_toast/cherry_toast.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'dart:io';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Draco GUI',
      home: const HomePage(),
    );
  }
}
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  FilePickerResult? filesToCompress;
  String? outputPath;
  bool processing = false;

  List<Widget> generateListOfFiles(List<PlatformFile> paths){
    List<Widget> widgets = [];
    for(PlatformFile platformFile in paths){
      widgets.add(DisplayFiles(
        platformFile: platformFile,
      ));
    }
    return widgets;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Draco GUI",
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          spacing: 20,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GestureDetector(
              onTap: ()async{
                FilePickerResult? result = await FilePicker.pickFiles(
                  allowMultiple: true,
                  type: FileType.custom,
                  allowedExtensions: ["glb"],
                );
                setState(() {
                  filesToCompress = result;
                });
              },
              child: Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  border: Border.all(
                    width: 3,
                    color: Colors.black,
                  ),
                ),
                child: Text(
                  "Tap to pick files to compress",
                ),
              ),
            ),
            filesToCompress == null ? SizedBox() : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                Text(
                  "Files to compress:",
                ),
                Column(
                  spacing: 10,
                  children: generateListOfFiles(
                    filesToCompress!.files,
                  ),
                ),
                GestureDetector(
                  onTap: ()async{
                    //Pick output folder
                    String? outputDirectory = await FilePicker.getDirectoryPath();
                    //Compress each file and display a toast notification for each
                    if(outputDirectory != null){
                      setState(() {
                        processing = true;
                      });
                      for(PlatformFile platformFile in filesToCompress!.files){
                        String outputFile = "$outputDirectory/${platformFile.name.substring(0,platformFile.name.indexOf(".glb"))}_compressed.glb";
                        //gltf-transform optimize input.glb output.glb --compress draco
                        await Process.run("gltf-transform", ["optimize", platformFile.path!, outputFile, "--compress", "draco"], runInShell: true);
                        CherryToast.success(
                          title: Text(outputFile),
                        ).show(context);
                      }
                      setState(() {
                        processing = false;
                      });
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      border: Border.all(
                        width: 3,
                        color: Colors.black,
                      ),
                    ),
                    child: Text(
                      "Tap to pick output folder and compress",
                    ),
                  ),
                ),
                Text(
                  processing ? "Processing files..." : "Not processing anything",
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
class DisplayFiles extends StatelessWidget {
  const DisplayFiles({
    super.key,
    required this.platformFile,
  });
  final PlatformFile platformFile;
  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        Icons.insert_drive_file,
      ),
      title: Text(
        platformFile.path ?? "Invalid path",
      ),
    );
  }
}