# plus-beacon-button-configuration-ios

`plus-beacon-button-configuration-ios` は、`+Beaconボタン`向けの iOS サンプル設定アプリです。

+Beaconボタンを利用した iOS アプリを開発する方向けに、NFC設定、Bluetooth® LE設定、iBeacon探索の実装例を提供します。

App Storeで公開されている「+Beaconボタン」アプリとは別物です。

NDEFコマンドの操作を中心に参考にしてください。

iBeacon,Bluetooth®︎ LEの操作は参考として設置してありますが、一般的なフォーマットに従った形になります。

+Beaconボタンの仕様書を参照して、ご利用目的に合わせた機能の導入を推奨します。

## 主な機能

### NFCによる設定確認・変更

NFCを使用して、+Beaconボタンの設定確認・変更を行います。

使用しているフレームワーク:

- CoreNFC

対応しているNDEFコマンド:

- `RAB`: ビーコン設定の読み取り
- `WAB`: ビーコン設定の書き込み
- `WSS`: 動作状態を動作中に移行
- `WSE`: 動作状態を停止中に移行
- `WPC`: PINコード変更

### Bluetooth® LEによる設定確認・変更

Bluetooth® LEで +Beaconボタンに接続し、設定の確認・変更を行います。

使用しているフレームワーク:

- CoreBluetooth

主な処理:

- +Beaconボタンのスキャン
- デバイスへの接続
- 各Characteristicの読み取り
- 各Characteristicへの書き込み

### iBeaconの登録と探索

+Beaconボタンより、Beacon0,Beacon1,Beacon2の情報を取得します。

各ビーコンのUUID,MAJOR,MINORの組み合わせを登録し、登録済みのUUIDでRangingを行います。

使用しているフレームワーク:

- CoreLocation

処理の流れ:

1. NFCでビーコンのUUID情報を取得
2. 1と同時に`uuid`, `major`, `minor` の組み合わせをスマホに登録
3. 登録済みUUID情報でRangingを開始
4. 発見したビーコンを画面に表示

## 対応環境

- iOS 16.0以上
- Xcode 26以上
- Swift 5.0
- ＋Beaconボタン（その他の＋Beaconシリーズ製品には対応していません）

注意: App Storeで公開されている「+Beaconボタン」アプリは iOS 17以上対応です。


## プロジェクト構成

```text
App/
Features/
NFC/
Beacon/
Bluetooth/
Shared/
```

## 注意事項

### PINコード

初期PINコードを変更した場合、必ず変更後のPINコードを記憶しておいてください。

PINコードを忘れた場合、NFCコマンドの実行およびBluetooth接続ができなくなります。

### 工場出荷時の動作状態

工場出荷時のビーコンは、動作状態が「停止中」になっています。

Bluetoothの電波を発信するには、動作状態を「動作中」に変更してください。

### Bluetooth® LE接続のタイムアウト

Bluetooth接続後、3分間読み取りまたは書き込みが行われない状態が続くと、自動で切断されます。

## OSSとしての位置づけ

このリポジトリは、+Beaconボタンを購入された方が iOS アプリを作成する際のサポート用サンプルアプリです。

MITライセンスに基づき、実装を自由にコピーして自社アプリへ移植できます。

## サポート

[問い合わせ](https://www.braveridge.com/contact/)

[製品ページ](https://www.braveridge.com/product/plus_beacon_button)

## ライセンス

MIT License
