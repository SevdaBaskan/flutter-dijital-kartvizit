// main.dart

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart'; // Bu dosya 'flutterfire configure' ile oluştu
import 'edit_profile_page.dart'; // Bu, oluşturduğumuz diğer sayfa

// Uygulamayı Firebase ile başlatan ana fonksiyon
void main(List<String> args) async {
  // Flutter'ın hazır olduğundan emin ol
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase'i başlat
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Uygulamayı çalıştır
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Veritabanı akışını (stream) burada tanımlıyoruz
    final Stream<DocumentSnapshot> kartvizitStream = FirebaseFirestore.instance
        .collection('kullanicilar')
        .doc('kartvizit_sahibi')
        .snapshots(); // '.snapshots()' canlı dinleme sağlar

    return MaterialApp(
      debugShowCheckedModeBanner:
          false, // Sağ üstteki "Debug" etiketini kaldırır
      home: StreamBuilder<DocumentSnapshot>(
        stream: kartvizitStream,
        builder: (BuildContext context, AsyncSnapshot<DocumentSnapshot> snapshot) {
          // ---- Hata ve Yüklenme Durumları ----
          if (snapshot.hasError) {
            return Scaffold(
              body: Center(child: Text('Bir hata oluştu: ${snapshot.error}')),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Scaffold(
              body: Center(
                child: Text(
                  'Veritabanında "kartvizit_sahibi" belgesi bulunamadı.',
                ),
              ),
            );
          }
          // ---- Durumlar Bitiş ----

          // Veri geldiyse, 'data' değişkenine al
          Map<String, dynamic> data =
              snapshot.data!.data() as Map<String, dynamic>;

          // Veri geldikten sonra ana ekran (Scaffold) oluşturulur
          return Scaffold(
            backgroundColor: Colors.teal[50],
            appBar: AppBar(
              title: Text('Dijital Kartvizit'),
              backgroundColor: Colors.teal[800],
              elevation: 0, // AppBar'ın gölgesini kaldırır
              actions: [
                // Düzenle Butonu
                IconButton(
                  icon: Icon(Icons.edit),
                  onPressed: () {
                    // Düzenleme sayfasına git ve 'data'yı da yanında götür
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditProfilePage(data: data),
                      ),
                    );
                  },
                ),
              ],
            ),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 60.0,
                    backgroundImage: NetworkImage(
                      // 'null' gelirse varsayılan resim kullan (ve yazım hatası düzeltildi)
                      data['profilResmiUrl'] ??
                          'https://via.placeholder.com/150',
                    ),
                    backgroundColor: Colors.grey,
                  ),
                  SizedBox(height: 15.0),
                  Text(
                    data['isim'] ?? 'İsim Bulunamadı',
                    style: TextStyle(
                      fontSize: 28.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal[900],
                    ),
                  ),
                  Text(
                    data['unvan'] ?? 'Unvan Yok',
                    style: TextStyle(
                      fontSize: 16.0,
                      color: Colors.teal[700],
                      letterSpacing: 2.0,
                    ),
                  ),
                  // İsim ve unvan arasına ayırıcı çizgi
                  SizedBox(
                    height: 20.0,
                    width: 200.0,
                    child: Divider(color: Colors.teal[300]),
                  ),

                  // Telefon Bilgisi İçin Şık Kart
                  Card(
                    margin: EdgeInsets.symmetric(
                      vertical: 10.0,
                      horizontal: 25.0,
                    ),
                    child: ListTile(
                      leading: Icon(Icons.phone, color: Colors.teal[900]),
                      title: Text(
                        data['telefon'] ?? 'Telefon Yok',
                        style: TextStyle(
                          color: Colors.teal[900],
                          fontSize: 16.0,
                        ),
                      ),
                    ),
                  ),

                  // E-posta Bilgisi İçin Şık Kart
                  Card(
                    margin: EdgeInsets.symmetric(
                      vertical: 10.0,
                      horizontal: 25.0,
                    ),
                    child: ListTile(
                      leading: Icon(Icons.email, color: Colors.teal[900]),
                      title: Text(
                        // 'null' gelirse varsayılan metin (ve yazım hatası düzeltildi)
                        data['email'] ?? 'E-posta Yok',
                        style: TextStyle(
                          color: Colors.teal[900],
                          fontSize: 16.0,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
