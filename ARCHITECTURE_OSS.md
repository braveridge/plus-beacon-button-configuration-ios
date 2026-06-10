# plus-beacon-button-configuration Architecture

このドキュメントは、OSS利用者が必要な機能だけを迷わず追えるようにするための読み方ガイドです。
このアプリは大きく次の3機能に分かれます。

- `NFC`: NFCで設定確認・変更を行う
- `Beacon`: NFCから取得したUUID情報を登録し、iBeaconとして探索する
- `Bluetooth`: Bluetooth LEで接続し、Characteristicを読み書きする


NDEFコマンドの操作を中心に参考にしてください。

iBeacon,Bluetooth®︎ LEの操作は参考として設置してありますが、一般的なフォーマットに従った形になります。

+Beaconボタンの仕様書を参照して、ご利用目的に合わせた機能の導入を推奨します

## 基本の読み方

各機能はおおむね次の順番で読めます。

```text
Features
→ UseCases
→ Repository
→ PlatformAdapter
→ Low-level implementation
```

画面の動きから追いたい場合は `Features` から読みます。

## NFC

### 読む順番

```text
Features/NFC/NFCViewModel.swift
→ NFC/UseCases/RABUseCase.swift など
→ NFC/Platform/NFCRepository.swift
→ NFC/Platform/NFCPlatformAdapter.swift
→ NFC/Platform/LowLevel/NFCManager.swift
```

### コマンドごとの入口

- `RABUseCase`: 全設定読み込み
- `WABUseCase`: 全設定書き込み
- `WSSUseCase`: 動作中に変更
- `WSEUseCase`: 停止中に変更
- `WPCUseCase`: Pincode変更

### レスポンスの流れ

`RAB` は、NDEFへ `RAB` を書き込んだあと、pollingでreadして `TAB` を受け取るところまでが1つの処理です。

RABコマンドの内容に欠落、間違い、PINコード違い、などがある場合`TAB`ではなく`TRR`で失敗が返ってきます。

```text
RABCommand
→ NDEFMessageFactory
→ NFCManager write
→ NFCManager read
→ NFCResponseInterpreter
→ TABResponse
```

`WAB/WSS/WSE/WPC` は、コマンドを書き込んだあと、pollingでreadして `TRR` を受け取り、そこで成功/失敗を判定します。

```text
WABCommand / WSSCommand / WSECommand / WPCCommand
→ NDEFMessageFactory
→ NFCManager write
→ NFCManager read
→ NFCResponseInterpreter
→ TRRResponse
```


## Beacon

### 読む順番

```text
Features/Beacon/BeaconViewModel.swift
→ NFC/UseCases/RegisterBeaconsFromNFCUseCase.swift
→ Beacon/UseCases/StartRangingRegisteredBeaconsUseCase.swift
→ Beacon/Platform/BeaconRepository.swift
→ Beacon/Platform/BeaconPlatformAdapter.swift
→ Beacon/Platform/CoreLocationBeaconRanger.swift
```

### 処理の流れ

Beacon機能は、NFCで取得した `uuid/major/minor` を登録し、その登録情報を使ってCoreLocationでRangingします。

```text
NFCでTAB取得
→ TABResponse.beaconUUIDs / configuration.slots
→ RegisteredBeaconStore
→ StartRangingRegisteredBeaconsUseCase
→ BeaconRepository
→ CoreLocationBeaconRanger
```


## Bluetooth

### 読む順番

```text
Features/Bluetooth/BluetoothViewModel.swift
→ Bluetooth/Platform/BluetoothRepository.swift
→ Bluetooth/Platform/BluetoothPlatformAdapter.swift
→ Bluetooth/Platform/BluetoothCentralManager.swift
```

## Shared

`Shared` は、NFC / Beacon / Bluetooth の複数機能で使う共通モデルと変換処理です。
