[README](../../README.md) > [ドキュメント一覧](../README.md) > システム設計

# システム設計

## 画面遷移図

Figmaリンク：[わんわんとリスト 画面遷移図](https://www.figma.com/design/8GAUWcXwTAp2HqJGEBODIF/%E7%94%BB%E9%9D%A2%E9%81%B7%E7%A7%BB%E5%9B%B3-%E3%82%8F%E3%82%93%E3%82%8F%E3%82%93%E3%81%A8%E3%83%AA%E3%82%B9%E3%83%88-?node-id=0-1&p=f&t=WXC9Kk3mYUeXWoad-0)

## ER図

[![ER図](../../public/er_diagram.png)](https://gyazo.com/6495af72697604c2c39da25ec1e1799f)

### random_wantsとwantsの関係

`random_wants`は、やりたいことガチャで提案する候補を管理するテーブル。<br>
`wants`は、ユーザーが実際に登録したやりたいことを管理するテーブル。

両テーブルは外部キーによる関連付けを行わず、独立したデータとして管理している。<br>
ガチャから登録する際は、提案された内容をそのまま登録する場合と、ユーザーが内容を編集して登録する場合がある。そのため、提案内容をコピーして登録することで、`random_wants`のデータが更新・削除された場合でも、ユーザーが登録した時点の内容を保持できる設計としている。
