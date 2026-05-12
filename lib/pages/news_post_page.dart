import 'package:flutter/material.dart';
import '../services/news_service.dart';
import 'dart:io';

import 'package:image_picker/image_picker.dart';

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

    return Scaffold(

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
              maxLines: 8,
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
              activeColor: const Color(0xFF7A5A3A),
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

                onPressed: () async {

                  try {

                    await NewsService.createNews(

                      titleJa: titleController.text,

                      bodyJa: bodyController.text,

                      isPublished: isPublished,

                      imageFile: selectedImage,

                    );

                    ScaffoldMessenger.of(context).showSnackBar(

                      const SnackBar(
                        content: Text('ニュース投稿完了'),
                      ),

                    );

                    titleController.clear();

                    bodyController.clear();

                  } catch (e) {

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
    );
  }
}