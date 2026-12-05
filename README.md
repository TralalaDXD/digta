# DIGTA Invite — Prototype v0.3
> ### Contributed by Mbak AI a.k.a ChatGPT, Managed by Aris Ahmad a.k.a DIGTA founder.

Prototype katalog undangan digital dengan arah **Midnight Navy & Champagne** untuk tampilan desktop.

## Struktur

- `index.html` — halaman utama katalog.
- `assets/css/` — stylesheet.
- `assets/js/` — interaksi JavaScript.
- `assets/images/` — favicon dan aset identitas sementara.
- `assets/templates/` — ilustrasi contoh desain undangan untuk prototype.
- `pages/` — disiapkan untuk halaman tambahan.

## Fitur

- Filter kategori.
- Preview modal responsif.
- Favorit tersimpan di LocalStorage.
- Tema terang/gelap tersimpan di LocalStorage.
- Navigasi mobile.
- Animasi reveal saat scroll yang menghormati `prefers-reduced-motion`.
- Desktop menggunakan palet Midnight Navy & Champagne.
- Hero desktop diringkas menjadi pengenalan DIGTA Invite dan katalog langsung menyusul.
- Grid katalog desktop 4 kolom.
- Layout dan aturan responsif tablet/mobile dari v0.2 dipertahankan.
- SEO dasar, Open Graph, dan favicon sementara.

## Catatan aset

Logo resmi DIGTA belum disertakan pada sumber yang tersedia. Header masih menggunakan wordmark teks sementara. Enam ilustrasi SVG pada `assets/templates/` adalah artwork demo untuk menguji komposisi katalog, bukan desain undangan final. Favicon juga masih sementara.

## Menjalankan secara lokal

Buka `index.html` melalui browser. Tidak memerlukan proses build atau dependency tambahan. Koneksi internet hanya diperlukan untuk memuat Google Fonts; jika tidak tersedia, font fallback akan digunakan.

## Versi aset

CSS dan JavaScript menggunakan query versi `v=0.3`. Naikkan versinya setiap kali file terkait diperbarui agar browser mengambil aset terbaru.

## Catatan revisi v0.3

- Arah warna desktop diubah menjadi Midnight Navy & Champagne dengan latar ivory.
- Hero desktop diringkas menjadi perkenalan; ilustrasi hero yang besar dihilangkan agar katalog lebih cepat terlihat.
- Bagian intro terpisah disembunyikan pada desktop karena fungsi perkenalannya sudah diambil alih hero.
- Katalog dimulai tepat setelah hero dan tetap menggunakan grid empat kolom.
- Tema gelap desktop diselaraskan dengan palet navy.
- Layout tablet dan mobile tidak diubah pada revisi ini.
- Fitur filter, favorit, preview modal, tema, dan navigasi tetap dipertahankan.
