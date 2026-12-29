import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/photo.dart';

class PhotoService {
  final _db = Supabase.instance.client;
  static const _table = 'photos'; // samakan dengan SQL
  static const _bucket = 'photos'; // samakan dengan SQL

  Stream<List<Photo>> streamPhotos() {
    return _db
        .from(_table)
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((rows) => rows.map(Photo.fromMap).toList());
  }

  Future<List<Photo>> getPhotos({String? keyword}) async {
    var query = _db.from(_table).select();
    if (keyword != null && keyword.isNotEmpty) {
      query = query.ilike('title', '%$keyword%');
    }
    final rows = await query.order('created_at', ascending: false);
    return rows.map(Photo.fromMap).toList();
  }

  Future<Photo> createPhoto({
    required String title,
    String? description,
    required XFile image,
  }) async {
    final path = await _upload(image);
    final row = await _db.from(_table).insert({
      'title': title,
      'description': description,
      'image_path': path,
      'image_url': _db.storage.from(_bucket).getPublicUrl(path),
    }).select().single();
    return Photo.fromMap(row);
  }

  Future<Photo> updatePhoto({
    required Photo photo,
    required String title,
    String? description,
    XFile? newImage,
  }) async {
    final data = <String, dynamic>{
      'title': title,
      'description': description,
    };
    if (newImage != null) {
      final path = await _upload(newImage);
      data['image_path'] = path;
      data['image_url'] = _db.storage.from(_bucket).getPublicUrl(path);
    }
    final row = await _db
        .from(_table)
        .update(data)
        .eq('id', photo.id)
        .select()
        .single();
    if (newImage != null) {
      await _db.storage.from(_bucket).remove([photo.imagePath]);
    }
    return Photo.fromMap(row);
  }

  Future<void> deletePhoto(Photo photo) async {
    await _db.from(_table).delete().eq('id', photo.id);
    await _db.storage.from(_bucket).remove([photo.imagePath]);
  }

  Future<String> _upload(XFile image) async {
    final path = '${DateTime.now().millisecondsSinceEpoch}_${image.name}';
    await _db.storage.from(_bucket).uploadBinary(
      path,
      await image.readAsBytes(),
      fileOptions: FileOptions(contentType: image.mimeType),
    );
    return path;
  }
}
final photoService = PhotoService();
