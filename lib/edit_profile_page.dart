// edit_profile_page.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditProfilePage extends StatefulWidget {
  // Ana sayfadan gönderilen veriyi tutmak için bir değişken
  final Map<String, dynamic> data;

  // Kurucu metot (constructor) - veriyi 'required' olarak alır
  const EditProfilePage({super.key, required this.data});

  @override
  // ignore: library_private_types_in_public_api
  _EditProfilePageState createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  // Metin kutularını yönetmek için 'Controller'lar
  late TextEditingController _isimController;
  late TextEditingController _unvanController;
  late TextEditingController _telefonController;
  late TextEditingController _emailController;

  // "Kaydet" butonuna basıldığında yüklenme animasyonu için
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Sayfa ilk açıldığında, controller'ları ana sayfadan gelen 'data' ile doldurur.
    _isimController = TextEditingController(text: widget.data['isim'] ?? '');
    _unvanController = TextEditingController(text: widget.data['unvan'] ?? '');
    _telefonController = TextEditingController(
      text: widget.data['telefon'] ?? '',
    );
    _emailController = TextEditingController(text: widget.data['email'] ?? '');
  }

  // Sayfa kapandığında controller'ları hafızadan temizler
  @override
  void dispose() {
    _isimController.dispose();
    _unvanController.dispose();
    _telefonController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  // Değişiklikleri Firebase'e kaydedecek ana fonksiyon
  Future<void> _saveChanges() async {
    if (_isLoading) return; // Zaten kaydediyorsa tekrar basmayı engelle

    setState(() {
      _isLoading = true; // Yükleniyor...
    });

    try {
      // Firebase'deki 'kartvizit_sahibi' belgesini GÜNCELLE
      await FirebaseFirestore.instance
          .collection('kullanicilar')
          .doc('kartvizit_sahibi')
          .update({
            // Controller'lardaki güncel metinleri al ve Firebase'e yaz
            'isim': _isimController.text,
            'unvan': _unvanController.text,
            'telefon': _telefonController.text,
            'email': _emailController.text,
          });

      // İşlem başarılıysa...
      if (mounted) {
        // Altta "Başarıyla güncellendi" mesajı göster
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Profil başarıyla güncellendi!')),
        );
        // Ana sayfaya geri dön
        Navigator.pop(context);
      }
    } catch (e) {
      // Bir hata olursa...
      if (mounted) {
        // Hata mesajını göster
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Hata oluştu: $e')));
      }
    } finally {
      // İşlem bitince (başarılı ya da hatalı) yükleniyor durumunu bitir
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profili Düzenle'),
        backgroundColor: Colors.teal[800],
      ),
      // SingleChildScrollView: Klavye açıldığında ekranın taşmasını engeller,
      // kaydırma özelliği ekler.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // İsim için metin kutusu
            TextField(
              controller: _isimController,
              decoration: InputDecoration(
                labelText: 'İsim Soyisim',
                border: OutlineInputBorder(), // Kutucukları daha belirgin yapar
              ),
            ),
            SizedBox(height: 16),
            // Unvan için metin kutusu
            TextField(
              controller: _unvanController,
              decoration: InputDecoration(
                labelText: 'Unvan',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16),
            // Telefon için metin kutusu
            TextField(
              controller: _telefonController,
              decoration: InputDecoration(
                labelText: 'Telefon',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16),
            // E-posta için metin kutusu
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'E-posta',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 32),

            // Kaydet Butonu
            _isLoading
                ? CircularProgressIndicator() // Eğer yükleniyorsa animasyon göster
                : ElevatedButton(
                    onPressed: _saveChanges,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal[700],
                      padding: EdgeInsets.symmetric(
                        horizontal: 50,
                        vertical: 15,
                      ),
                      textStyle: TextStyle(fontSize: 16),
                    ), // Kaydet fonksiyonunu çağır
                    child: Text('Kaydet'),
                  ),
          ],
        ),
      ),
    );
  }
}
