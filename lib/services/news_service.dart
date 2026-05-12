import 'dart:io';

import '../supabase.dart';

class NewsService {

  static Future<void> createNews({

    required String titleJa,
    required String bodyJa,
    required bool isPublished,
    File? imageFile,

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

    // DB保存

    await supabase.from('world_news').insert({

      'title_ja': titleJa,

      'body_ja': bodyJa,

      'ispublished': isPublished,

      'imageurl': imageUrl,

    });

  }

}