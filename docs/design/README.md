[README](../../README.md) > [ドキュメント一覧](../README.md) > システム設計

# システム設計

## 画面遷移図

Figmaリンク：[わんわんとリスト 画面遷移図](https://www.figma.com/design/8GAUWcXwTAp2HqJGEBODIF/%E7%94%BB%E9%9D%A2%E9%81%B7%E7%A7%BB%E5%9B%B3-%E3%82%8F%E3%82%93%E3%82%8F%E3%82%93%E3%81%A8%E3%83%AA%E3%82%B9%E3%83%88-?node-id=0-1&p=f&t=WXC9Kk3mYUeXWoad-0)

## ER図

[![ER図](public/er_diagram.png)](https://gyazo.com/6495af72697604c2c39da25ec1e1799f)

### random_wantsとwantsの関係

※ `random_wants`テーブルは、`wants`テーブルへ登録する際のコピー元データとして利用する。<br>外部キー(`random_wants.id`と`wants.content_id`)での関連付けはせず、それぞれ独立したテーブルとして管理する。<br>
`random_wants`は、やりたいことガチャの「やりたいこと候補」を管理するテーブルであり、`wants`はユーザーが実際に登録したやりたいことを管理するテーブルである。両者は役割が異なるため、独立したデータとして保持する。<br>
また、ユーザーはランダム提案された内容をそのまま登録する場合と、内容を編集して登録する場合の両方があるため、登録時に`random_wants`の内容をコピーして、`wants`への登録に活用する。この設計により、`random_wants`のデータが更新・削除されても、`wants`にはユーザーが登録した時点の内容を保持できる。
