import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../supabase.dart';

class NewsService {

  static Future<void> createNews({

    required String titleJa,
    required String bodyJa,
    required bool isPublished,

    File? imageFile,

    VoidCallback? onTranslated,

  }) async {

    String? imageUrl;

    // 画像アップロード

    if (imageFile != null) {

      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}.jpg';

      await supabase.storage
          .from('world-news-images')
          .upload(
            fileName,
            imageFile,
          );

      imageUrl = supabase.storage
          .from('world-news-images')
          .getPublicUrl(fileName);

    }

    // 翻訳Function呼び出し

    final functionUrl =
        'https://ikezocnvlrhluxhxwfug.supabase.co/functions/v1/translate-news';

    final response = await http.post(

      Uri.parse(functionUrl),

      headers: {

        'Content-Type': 'application/json',

        
      },

      body: jsonEncode({

        'title': titleJa,
        'body': bodyJa,

      }),

    );

    print(response.body);

    final translated =
        jsonDecode(response.body);

    onTranslated?.call();

    // DB保存

    await supabase.from('world_news').insert({

      'title_ja': titleJa,
      'body_ja': bodyJa,

      'title_en': translated['title_en'],
      'body_en': translated['body_en'],

      'title_zh': translated['title_zh'],
      'body_zh': translated['body_zh'],

      'title_ko': translated['title_ko'],
      'body_ko': translated['body_ko'],

      'ispublished': isPublished,

      'imageurl': imageUrl,

    });

  }

}
