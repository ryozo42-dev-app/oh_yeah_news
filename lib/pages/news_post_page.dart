import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/news_service.dart';

class NewsPostPage extends StatefulWidget {
  const NewsPostPage({super.key});

  @override
  State<NewsPostPage> createState() => _NewsPostPageState();
}

class _NewsPostPageState extends State<NewsPostPage> {

  final titleController = TextEditingController();

  final bodyController = TextEditingController();

  File? selectedImage;

  final picker = ImagePicker();

  bool isPublished = true;

  bool isLoading = false;

  String loadingText = '翻訳中...';

  bool isSuccess = false;

  Future<void> pickImage() async {

    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (pickedFile != null) {

      setState(() {

        selectedImage = File(pickedFile.path);

      });

    }

  }

  @override
  Widget build(BuildContext context) {

    return Stack(

      children: [

        Scaffold(

          appBar: AppBar(
            title: const Text(
              'News Post',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: const Color(0xFF7A5A3A),
            centerTitle: true,
          ),

          body: SingleChildScrollView(

            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                const SizedBox(height: 10),

                const Text(
                  '画像',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                GestureDetector(

                  onTap: pickImage,

                  child: Container(
                    width: double.infinity,
                    height: 180,

                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.black12,
                      ),
                    ),

                    child: selectedImage == null

                        ? const Center(
                            child: Text(
                              'タップして画像選択',
                            ),
                          )

                        : ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.file(
                              selectedImage!,
                              fit: BoxFit.cover,
                            ),
                          ),

                  ),

                ),

                const SizedBox(height: 30),

                const Text(
                  'タイトル',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    hintText: 'ニュースタイトル',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                const Text(
                  '本文',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                TextField(
                  controller: bodyController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: 'ニュース本文',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                SwitchListTile(
                  value: isPublished,
                  activeThumbColor: const Color(0xFF7A5A3A),
                  title: const Text(
                    '公開する',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onChanged: (value) {

                    setState(() {

                      isPublished = value;

                    });

                  },
                ),

                const SizedBox(height: 40),

                SizedBox(
                  width: double.infinity,
                  height: 55,

                  child: ElevatedButton(

                    onPressed: isLoading
                        ? null
                        : () async {

                            setState(() {

                              isLoading = true;

                              loadingText = '翻訳中...';

                            });

                            await Future.delayed(
                              const Duration(milliseconds: 300),
                            );

                            try {

                              await NewsService.createNews(

                                titleJa: titleController.text,

                                bodyJa: bodyController.text,

                                isPublished: isPublished,

                                imageFile: selectedImage,

                                onTranslated: () {

                                  if (!mounted) return;

                                  setState(() {

                                    loadingText = '投稿中...';

                                  });

                                },

                              );

                              if (!mounted) return;

                              setState(() {

                                isLoading = false;

                                isSuccess = true;

                              });

                              await Future.delayed(
                                const Duration(milliseconds: 1200),
                              );

                              if (!mounted) return;

                              setState(() {

                                isSuccess = false;

                              });

                              titleController.clear();

                              bodyController.clear();

                              selectedImage = null;

                            } catch (e) {

                              if (!mounted) return;

                              setState(() {

                                isLoading = false;

                              });

                              ScaffoldMessenger.of(context).showSnackBar(

                                SnackBar(
                                  content: Text(e.toString()),
                                ),

                              );

                            }

                          },

                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7A5A3A),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),

                    child: const Text(
                      '投稿する',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                  ),
                ),

                const SizedBox(height: 40),

              ],
            ),
          ),
        ),

        // ローディング

        if (isLoading)

          Container(

            color: Colors.black.withValues(alpha: 0.4),

            child: Center(

              child: Container(

                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    const SizedBox(
                      width: 32,
                      height: 32,
                      child: CircularProgressIndicator(),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      loadingText,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                  ],
                ),
              ),
            ),
          ),

        // 投稿完了

        if (isSuccess)

          Container(

            color: Colors.black.withValues(alpha: 0.4),

            child: Center(

              child: Container(

                padding: const EdgeInsets.symmetric(
                  horizontal: 36,
                  vertical: 28,
                ),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),

                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 60,
                    ),

                    SizedBox(height: 20),

                    Text(
                      '投稿完了！',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                  ],
                ),
              ),
            ),
          ),

      ],
    );
  }
}
