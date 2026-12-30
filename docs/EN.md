# Ngojek 0.2.0

[Indonesian guide](OPERASI.md) · [Download](https://github.com/hairift/Ngojek/releases/tag/v0.2.0) · [Interactive replay](https://github.com/hairift/Ngojek/releases/download/v0.2.0/simulasi.html)

Ngojek now separates customer, driver and merchant accounts. The app opens on an Indonesian sign-in screen. Live users cannot change roles from the dashboard. The server assigns the role when it authenticates a session. Driver and merchant registration require separate operator invitations.

## Try three clients on one phone

Choose **Simulasi 3 akun di satu HP**. The app starts a temporary loopback server and three independent WebSocket clients. Nothing is dispatched to the public. Closing the simulation discards the sample data.

1. As Pelanggan, choose Motor from Gedung Sate to Stasiun Bandung. Check the fare and tap Pesan.
2. As Pengemudi, select Motor, switch online and accept the request. As Pelanggan, check the driver's name and send a message.
3. As Pengemudi, mark arrival, start and finish the ride. As Pelanggan, confirm arrival in Pesanan.
4. Repeat with Kuliner. As Mitra, accept the order and mark it ready. The courier receives the offer only after that. Confirm delivery as the customer.

## Run a private server

Use the Windows executable or run **flutter pub get** and **dart run bin/server.dart**. Set KODE_MITRA and KODE_PENGEMUDI to separate long random invitation codes and DIREKTORI to a protected data directory. The default listener is 127.0.0.1 on port 8080. Configure a TLS reverse proxy with WebSocket upgrades and enter its HTTPS origin on each phone. Use separate email accounts. A new server starts with an empty catalog. Ask the merchant to add a menu item and the motorcycle driver to go online within 15 km of pickup.

Run **dart analyze**, **flutter test**, **dart test/alur.dart**, and **dart test/lintas_akun.dart**. The last test registers and signs in users on a temporary server, performs a ride and a meal delivery, verifies the merchant cannot read chat, and checks logout. The offline replay shows data snapshots, not an active server.

The prerelease targets controlled evaluation. It requires operator hosting for actual devices. One server process stores JSON on disk. No email verification, automated QRIS settlement, production fleet, background dispatch, emergency support or high availability is included. Cash and external QRIS are confirmed manually. Search, routing and map tiles use Photon, OSRM and OpenStreetMap. Trip endpoints, order history, pictures and chat remain on disk. Use synthetic data. iOS installation requires Apple signing and provisioning.

© Muhammad Arif Triyana. Personal evaluation only. [License](../LICENSE).
