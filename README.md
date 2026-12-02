# CustomSaveInstance

Roblox executor için geliştirilmiş **SaveInstance** aracıdır.  
Haritayı (mümkün olduğunca) client tarafında tarar, streaming/bypass adımlarını dener ve **UniversalSynSaveInstance (USSI)** ile `.rbxl` çıktısı almaya çalışır.

> Bu araç yalnızca eğitim/araştırma ve izinli kullanım içindir. Roblox ToS ihlalleri, hesap banı veya diğer riskler size aittir.

## Ne Düzeltildi?

- Bozuk/ölü `SynSaveInstance` URL'si değiştirildi; USSI için çalışan yedekli loader eklendi.
- `ReplicationFocus` taraması düzeltildi (önceki sürüm her partta focus değiştirip reset etmiyordu).
- Streaming bypass daha güvenli/temiz hale getirildi.
- UI `gethui()` / `CoreGui` uyumlu hale getirildi.
- Modüller (`Scanner`, `Serializer`, `StreamingBypass`, `TeleportBypass`) ayrıştırıldı ve hatalar giderildi.
- Hata/log çıktıları daha anlaşılır yapıldı.

## Dosyalar

- `main.lua` - Ana giriş scripti (UI + bypass + USSI ile kaydetme)
- `modules/Scanner.lua` - Servis/instance tarama modülü
- `modules/Serializer.lua` - Basit JSON snapshot dışa aktarma (tam `.rbxl` değildir)
- `modules/StreamingBypass.lua` - `RequestStreamAroundAsync` ile chunk yükleme
- `modules/TeleportBypass.lua` - `ReplicationFocus` grid taraması

## Executor Nasıl Takılır / Aktifleştirilir?

Aşağıdaki adımlar genel akıştır; kullandığın executor'e göre menü isimleri değişebilir.

1. **Güvenilir bir executor seç ve kur**
   - Sadece resmi/kaynağı belli executor kullan.
   - Rastgele "crack", "free key bypass", şüpheli Discord dosyalarından kaçın (malware riski çok yüksek).
   - Executor'un güncel olması gerekir; Roblox güncellemelerinden sonra çoğu executor çalışmaz.

2. **Roblox'u aç ve oyuna gir**
   - Önce normal şekilde oyuna gir.
   - Executor'u **yönetici olarak** çalıştırman gerekebilir (executor dokümanına bak).

3. **Attach / Inject yap**
   - Executor arayüzünde genelde `Attach`, `Inject`, `Connect` gibi bir buton olur.
   - Buna basınca executor Roblox işlemine bağlanır.
   - Başarılı olursa log/console'da "Attached/Injected" benzeri mesaj görürsün.

4. **Script'i yapıştır ve Execute et**
   - Script kutusuna kodu yapıştır.
   - `Execute` / `Run` butonuna bas.
   - Bu repodaki ana script için:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/aras737/CustomSaveInstance/main/main.lua"))()
```

5. **Çıktıyı kontrol et**
   - Script çalışınca ekranda durum UI'ı açılır.
   - USSI kaydı tamamlanınca dosya genelde executor'un `workspace` klasörüne kaydedilir.
   - Örnek çıktı adı: `Aras_Colossus_Map.rbxl` (veya USSI'nin seçtiği uzantı).

## Script Çalışmıyorsa

- **Executor desteklemiyor olabilir:** `writefile`, `HttpGet`, `loadstring`, `gethui`, `request` gibi fonksiyonlar gerekir.
- **HttpGet kapalı:** Executor ayarlarından HTTP/External Requests açık olmalı.
- **USSI yüklenemedi:** İnternet, raw GitHub erişimi veya executor HTTP kısıtı sorunu olabilir.
- **Save yarım kalıyor:** Büyük haritalarda bellek dolabilir; daha küçük `Mode`/daha az özellik deneyin.
- **Decompile çalışmıyor:** Executor'un decompiler desteği yoksa scriptler kaydedilemeyebilir.

## Notlar

- `main.lua`, USSI'yi öncelikli/yedekli kaynaktan yüklemeye çalışır; mümkünse cache'e yazar.
- Streaming etkin oyunlarda tam kopya garanti değildir; script chunk isteği yapar ama her şeyi zorlayamaz.
- `Serializer.lua` tam yer dosyası üretmez; hızlı JSON snapshot içindir.

## Sorumluluk Reddi

Bu proje olduğu gibi sunulur. Kullanımdan doğabilecek hesap kaybı, yasaklanma, veri kaybı veya diğer zararlardan repo sahibi/sorumlular sorumlu tutulamaz.