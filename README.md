# MATLAB ile Otonom Engelden Kaçan Robot Projesi

Bu proje, bir otonom kara aracının (İKA) önündeki engelleri ultrasonik sensör ile tespit edip L298N motor sürücü vasıtasıyla engellerden kaçmasını sağlayan bir gömülü sistem çalışmasıdır. Projenin tüm kontrol mimarisi, mantıksal döngüleri ve motor sürücü fonksiyonları **MATLAB Script** ortamında nesne yönelimli ve modüler olarak geliştirilmiştir.

##  Kullanılan Teknolojiler ve Donanımlar
* **Yazılım Geliştirme:** MATLAB R2026a
* **Donanım Paketi:** MATLAB Support Package for Arduino Hardware (Ultrasonic Kütüphanesi)
* **Mikrokontrolcü:** Arduino Uno R3
* **Sensör:** HC-SR04 Ultrasonik Mesafe Sensörü
* **Motor Sürücü:** L298N Çift H Köprüsü Sürücü Kartı
* **Motorlar:** 2 adet DC Motor

##  Pin Tanımlamaları ve Devre Mimarisi
* **Sol Motor Kontrolü:** IN1 -> D2, IN2 -> D3, ENA -> D9 (PWM Hız Pini)
* **Sağ Motor Kontrolü:** IN3 -> D4, IN4 -> D5, ENB -> D6 (PWM Hız Pini)
* **Ultrasonik Sensör:** Echo -> D12, Trig -> D13

##  Kodun Algoritma ve Çalışma Mantığı
Yazılım, sonsuz bir `while` döngüsü içerisinde donanımdan anlık veri akışı sağlayarak şu adımları izler:

1. **Veri Okuma:** `readDistance(sensor)` fonksiyonu ile robotun önündeki mesafe metre cinsinden anlık okunur.
2. **Karar Mekanizması:** Güvenli sınır olan **20 cm** (`esik_mesafe = 0.20`) kontrol edilir.
   * **Yol Açık İse:** `ileri_Git` fonksiyonu tetiklenir. Her iki motor da maksimum hızda (`1.0` Duty Cycle) ileri doğru sürülür.
   * **Engel Algılandı İse:** * `motoru_Durdur` fonksiyonu çağrılarak eylemsizlik momenti kırılır ve robot anlık durdurulur.
     * `geri_Git` fonksiyonu ile robot 1 saniye geri alınarak engelden uzaklaştırılır.
     * `saga_Don` fonksiyonu ile sol motor ileri, sağ motor geri sürülerek robot 0.8 saniye kendi ekseninde sağa doğru döner.
3. **Güvenli Kapanış (Try-Catch):** Kod mimarisinde donanım kopmaları veya ani durdurmalar için `try-catch` bloğu kullanılmıştır. Program kesintiye uğradığı an `catch` bloğu motorları otomatik olarak kapatır ve sistemin kontrolden çıkmasını engeller.

##  Sistemi Çalıştırma Talimatı
1. Arduino Uno kartınızı USB kablosu ile bilgisayarınıza bağlayın.
2. MATLAB Komut Penceresinde (Command Window) `arduinoSetup` komutunu çalıştırarak açılan sihirbazdan **Ultrasonic** kütüphanesini seçip kurulumu tamamlayın.
3. `ArduinoEngeldenKaçanRobotProjesi.m` dosyasındaki `COM3` port tanımını, bilgisayarınızın atadığı port numarasıyla (Örn: `COM4`, `COM5`) güncelleyin.
4. Üst menüdeki yeşil **Run** butonuna basarak otonom kontrolü başlatın.
