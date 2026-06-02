% MATLAB Arduino Engelden Kaçan Robot Projesi

% 1. Arduino Bağlantısını Başlat
clear a;
clc;
fprintf('Arduino bağlantısı kuruluyor...\n');
a = arduino('COM3', 'Uno', 'Libraries', 'Ultrasonic'); 

% 2. Pin Tanımlamaları (Arduino kodunuzla aynı)
IN1 = 'D2';
IN2 = 'D3';
IN3 = 'D4';
IN4 = 'D5';
ENA = 'D9';
ENB = 'D6';
Echo = 'D12';
Trig = 'D13';

% Mesafe Sensörü Nesnesi Oluşturma
% MATLAB'in hazır Ultrasonic kütüphanesini kullanıyoruz
sensor = ultrasonic(a, Trig, Echo);

% Sınır Mesafe Değeri (Metre cinsinden, 0.20 = 20 cm)
esik_mesafe = 0.20; 

% Motor Hız Tanımlamaları (0 ile 1 arası değer alır)
% Arduino'daki 255 değeri MATLAB'de 1'e, 0 ise 0'ya karşılık gelir.
hiz_sol = 1.0; 
hiz_sag = 1.0;

fprintf('Robot başlatıldı. Döngü çalışıyor...\n');

% 3. Ana Döngü (Arduino loop fonksiyonu gibi)
while true
    try
        % Sensörden mesafeyi oku (Metre cinsinden döner)
        mesafe = readDistance(sensor);
        fprintf('Ölçülen Mesafe: %.2f cm\n', mesafe * 100);
        
        % Engel Kontrolü
        if mesafe < esik_mesafe
            fprintf('!! Engel algılandı, yön değiştiriliyor !!\n');
            
            % Önce dur, sonra geri git ve dön
            motoru_Durdur(a, ENA, ENB);
            pause(0.2);
            
            geri_Git(a, IN1, IN2, IN3, IN4, ENA, ENB, hiz_sol, hiz_sag);
            pause(1); % 1 saniye geri git
            
            saga_Don(a, IN1, IN2, IN3, IN4, ENA, ENB, hiz_sol, hiz_sag);
            pause(0.8); % 0.8 saniye sağa dönerek engelden kaç
            
        else
            % Önü açıksa ileri gitmeye devam et
            ileri_Git(a, IN1, IN2, IN3, IN4, ENA, ENB, hiz_sol, hiz_sag);
        end
        
        % İşlemciyi yormamak için küçük bir gecikme
        pause(0.1); 
        
    catch ME
        % Döngüden çıkılırsa motorları güvenle durdur
        motoru_Durdur(a, ENA, ENB);
        rethrow(ME);
    end
end

%Yardımcı Fonksiyonlar (Hareket Komutları)

function motoru_Durdur(a, ENA, ENB)
    writePWMDutyCycle(a, ENA, 0);
    writePWMDutyCycle(a, ENB, 0);
end

function ileri_Git(a, IN1, IN2, IN3, IN4, ENA, ENB, hiz_sol, hiz_sag)
    writeDigitalPin(a, IN1, 1);
    writeDigitalPin(a, IN2, 0);
    writeDigitalPin(a, IN3, 1);
    writeDigitalPin(a, IN4, 0);
    writePWMDutyCycle(a, ENA, hiz_sol);
    writePWMDutyCycle(a, ENB, hiz_sag);
end

function geri_Git(a, IN1, IN2, IN3, IN4, ENA, ENB, hiz_sol, hiz_sag)
    writeDigitalPin(a, IN1, 0);
    writeDigitalPin(a, IN2, 1);
    writeDigitalPin(a, IN3, 0);
    writeDigitalPin(a, IN4, 1);
    writePWMDutyCycle(a, ENA, hiz_sol);
    writePWMDutyCycle(a, ENB, hiz_sag);
end

function saga_Don(a, IN1, IN2, IN3, IN4, ENA, ENB, hiz_sol, hiz_sag)
    % Sol motor ileri, Sağ motor geri
    writeDigitalPin(a, IN1, 1);
    writeDigitalPin(a, IN2, 0);
    writeDigitalPin(a, IN3, 0);
    writeDigitalPin(a, IN4, 1);
    writePWMDutyCycle(a, ENA, hiz_sol);
    writePWMDutyCycle(a, ENB, hiz_sag);
end

function sola_Don(a, IN1, IN2, IN3, IN4, ENA, ENB, hiz_sol, hiz_sag)
    % Sağ motor ileri, Sol motor geri
    writeDigitalPin(a, IN1, 0);
    writeDigitalPin(a, IN2, 1);
    writeDigitalPin(a, IN3, 1);
    writeDigitalPin(a, IN4, 0);
    writePWMDutyCycle(a, ENA, hiz_sol);
    writePWMDutyCycle(a, ENB, hiz_sag);
end