<p align="center"><img src="../assets/logo.png" width="88" alt="Ngojek"></p>

# Ngojek for Android and iOS

[Indonesian guide and screenshots](../README.md) · [Android preview](https://github.com/hairift/Ngojek/releases)

Ngojek is a Flutter pilot for requesting a motorcycle, a car for four, a larger car for six, or a meal. The interface is in Indonesian. Start in **Latihan** to try all three roles on one phone. This preview does not dispatch a commercial fleet.

## Try a trip

1. Open **Motor**. Keep Gedung Sate as the pickup, choose Stasiun Bandung and tap **Pesan**. Fares are illustrative and use straight-line distance. The road overlay uses OSRM when available.
2. In **Pesanan**, switch to **Pengemudi**, select Motor and go online. Tap **Ambil pesanan**. Return to **Pelanggan** to see the driver or send a message.
3. As the driver, tap **Mulai perjalanan** and then **Sudah dibayar • Selesai** to finish the simulation. Cash and external QRIS payments require manual confirmation. No money moves through the app.
4. Open **Mitra** to publish a menu item with a photo and stock switch. For food orders, the merchant marks the food ready before a motorcycle courier can claim it.

## Run a shared pilot

Install Flutter 3.47.1 and run the following from the repository root.

```sh
flutter pub get
dart analyze
flutter test
dart test/alur.dart
dart run bin/server.dart
```

Before starting the server, set the AKUN environment variable to a JSON object mapping separate random tokens to pairs of account ID and role. Use unique IDs, roles Pelanggan, Pengemudi or Mitra, and include the sample merchant with ID dapur. See the [PowerShell example](OPERASI.md). Run one process on 127.0.0.1 port 8080 behind a TLS reverse proxy. In **Akun**, enter the WSS address and a different token on each device.

Use synthetic data. Nearby eligible drivers can see open requests within 15 km. Live driver coordinates are shared with the assigned customer during pickup and travel. Search uses Photon, map tiles use OpenStreetMap and routing uses OSRM. These services receive search terms or location information. Server order records, messages, photos and trip endpoints persist in data.json. There is no automatic retention limit. Driver location updates require the app in the foreground. Reconnect with the same driver identity after interruption.

The pilot lacks commercial payment settlement, identity verification, incident handling, background notifications, production hosting and scale testing. Android release signing uses a private local key. iOS installation requires Apple signing and provisioning.

© Muhammad Arif Triyana. Personal evaluation only. See [LICENSE](../LICENSE).
