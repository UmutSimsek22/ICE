# 🍦 ICE! - Dondurmacı Kamyonu Simülasyonu

**ICE!**, sıcak ve renkli bir yaz gününde geçen, birinci şahıs (first-person) bakış açısıyla müşterilerin dondurma siparişlerini hazırlayıp servis ettiğimiz 2D bir simülasyon ve restoran yönetim oyunudur.

Godot Engine 4 (GDScript) kullanılarak geliştirilmiştir.

---

## 🎮 Oynanış ve Mekanikler

1. **Sipariş Alma:**
   - Pencereye gelen müşterilerin başının üstünde çizgi film tarzı düşünce balonu belirir.
   - Balon içinde müşterinin istediği aromalar (Çikolata, Vanilya, Çilek) ve adetleri gösterilir.

2. **Dondurma Hazırlama:**
   - **Kaşığı Alma:** Tezgahta duran dondurma kaşığına tıklayarak elinize alın.
   - **Top Alma / Geri Bırakma:** Küvetlerden istenen aromaya tıklayarak topu kaşığa alın. Başka bir aromaya geçmek isterseniz, elinizdeki aromanın küvetine tekrar tıklayarak topu geri bırakabilirsiniz.
   - **Külaha Ekleme:** Kaşıktaki dondurmayı külaha tıklayarak yerleştirin (külah en fazla 3 top alabilir).
   - **Kaşığı Yerine Koyma:** Dondurma hazırlığı tamamlandığında kaşığı tepsisine tıklayarak geri bırakın.

3. **Teslimat & Servis:**
   - Külahı tutup müşterinin üzerine sürükleyip bırakarak teslim edin.
   - Sipariş doğruysa müşteri sevinir, kasa sesi çalar ve top başına 1$ kazanırsınız.
   - Sipariş hatalıysa sol üstteki çöp kutusuna sürükleyip külahı dökebilir ve yenisini hazırlayabilirsiniz.

4. **Gün Döngüsü & Bakiye:**
   - Her oyun gününde 3 farklı müşteri gelir.
   - Müşteriler arasında 2 saniyelik doğal bekleme süresi bulunur.
   - Gün bittiğinde günlük satılan top sayısı, kazanılan para ve toplam kasa tutarını gösteren bir özet kartı açılır.
   - Kazanılan paralar sonraki günlerde sıfırlanmadan birikerek devam eder.

5. **Kontroller:**
   - **Sol Fare Tuşu:** Kaşık alma/bırakma, aroma seçme, külahı sürükleme.
   - **ESC Tuşu:** Oyunu duraklatma (Pause Menüsü: *Oyuna Dön*, *Menüye Dön*, *Oyundan Çık*).

---

## 📁 Proje Klasör Yapısı

```text
ICE/
├── assets/
│   ├── audio/              # Sentezlenmiş WAV ses efektleri ve fon müziği
│   │   ├── bell.wav        # Kapı zili sesi
│   │   ├── bgm.wav         # Sakin arka plan müziği (döngüsel)
│   │   ├── cash.wav        # Kasa / Para çınlama sesi
│   │   ├── click.wav       # Arayüz buton tıklama sesi
│   │   ├── error.wav       # Hatalı işlem / Yanlış teslim sesi
│   │   ├── scoop.wav       # Kaşık dondurma alma / külaha koyma sesi
│   │   └── trash.wav       # Çöp kutusu sesi
│   └── images/
│       ├── gameplay/       # Tezgah, müşteriler, kaşık varyasyonları, külah ve toplar
│       ├── menu/           # Başlık ekranı arka planı ve butonlar
│       └── ui/             # Para panosu, gün hapı, ses butonu ve ikonlar
├── scenes/
│   ├── Customer.tscn       # Müşteri ve sipariş balonu sahnesi
│   ├── Game.tscn           # Ana oynanış sahnesi
│   ├── HUD.tscn            # Skor, para, gün, ses ve ESC duraklatma arayüzü
│   ├── IceCreamStand.tscn  # Külah ve top ekleme mekaniği
│   └── MainMenu.tscn       # Ana menü, nasıl oynanır ve ayarlar sahnesi
├── scripts/
│   ├── Customer.gd
│   ├── Game.gd
│   ├── GameManager.gd      # Global oyun verisi (Bakiye, gün, ses ayarları)
│   ├── HUD.gd
│   ├── IceCreamStand.gd
│   ├── MainMenu.gd
│   └── SoundManager.gd     # Global ses yöneticisi
└── project.godot           # Godot proje konfigürasyonu
```

---

## 🚀 Kurulum ve Çalıştırma

1. **Godot Engine 4.x** sürümünü indirin ve açın.
2. **Import** (İçe Aktar) butonuna tıklayıp projedeki `project.godot` dosyasını seçin.
3. Editörün sağ üst köşesindeki **Oynat (F5)** butonuna basarak oyunu başlatın.
