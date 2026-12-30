# 画面の操作

専用のスクリプトは作らず、Computer Use などの操作ツールを直接使う。

## 操作の手段

| 手段 | できること | 使い方 |
|---|---|---|
| Orca の Computer Use（`orca computer`） | 読み取りと投票 | 普段のブラウザを操作できる。実際に投票できることを確認済み |
| Claude in Chrome | 読み取りと投票 | ログイン済みのブラウザに拡張機能がつながっているときに使う。Placemaker Tools では未検証 |
| Claude の Computer Use | 読み取りだけ | ブラウザへのクリックと入力はできない。投票には上の 2 つのどちらかを使う |

どれも使えなければ、判定と根拠だけを報告し、投票はユーザーに任せる。

## 守ること

- https://ja.foursquare.com/placemakers/active-tasks を開く。ログイン画面になったら、ユーザーにログインを頼んで待つ。
- Placemaker Tools のタブ以外に触れない。調べものは別の手段で行う。
- 画面を読む前と押す前に毎回、アドレスだけを確かめる。`foursquare.com/placemakers/` でなければ、中身を読まずにユーザーに知らせる。
- 1 回に押すのは 1 か所だけ。押したら読み直し、変わったことを確かめてから次へ進む。
- 画面を最前面に出す操作は、ユーザーの画面とキーボードを奪う。先に許可を得て、終わったら知らせる。

## Orca での操作

```sh
# ウインドウの番号を調べる（開き直すと変わる）
orca computer list-windows --app com.brave.Browser
# アドレスだけを確かめる
orca computer get-app-state --app com.brave.Browser --window-id <id> --query アドレス検索バー --no-screenshot
# 画面を読む（要素の番号は読むたびに変わる）
orca computer get-app-state --app com.brave.Browser --window-id <id>
# 番号を指定して押す、欄に入力する
orca computer click --app com.brave.Browser --window-id <id> --element-index <n>
orca computer set-value --app com.brave.Browser --window-id <id> --element-index <n> --value <文字>
```

- Brave 以外のブラウザでは `--app` を変える。
- 要素の番号を指定して押す。座標でのクリックやスクロールは届かないことがある。
- クリックは空振りすることがある。変わらなければ、読み直して新しい番号で押し直す。
- Enter などのキーを送らない。フォーカスの残った「Save」が押されたり、重なった別のウインドウに届いたりすることがある。ページの移動は画面内のリンクで行う。
- Filter などのメニューは、`--restore-window` で最前面に出さないと開けない。
- Placemaker Tools を他のウインドウで隠さない。描画が遅れ、古い内容を読むことがある。

## 投票の順序

1. 投票する項目で、Current か Suggested のラジオボタンを 1 つ押す。
2. 読み直し、選んだ方が `Value: 1`、もう一方が `Value: 0` になっていることを確かめる。
3. 残りの項目を Not sure にする。1 と 2 が済む前に押さない。選択が空振りしていると、投票する項目までスキップしてしまう。
4. もう一度読み直し、次の 3 つを確かめる。**1 つでも違えば保存しない。**
   - 場所名が、調べた場所と同じ
   - 投票する項目は、意図した方だけが `Value: 1`
   - それ以外の項目は、すべて Skipped
5. 「Save and go to next place」を 1 回だけ押す。変化が見えなければ押し直さず、XP と通知を確かめる。

## 画面の見方

- 一覧には場所名・住所・Veracity Rating・Review Types が並ぶ。場所名のリンクを押すとレビュー画面が開く。
- レビュー画面では、項目ごとに Current と Suggested のラジオボタン、Other Actions の Suggest / Not sure / × がある。1 つの場所に複数の項目が並ぶので、項目ごとに判定する。
- **Not sure**: その項目が「Skipped」になる。保存前なら Undo で戻せる。
- **Save and go to next place**: 押すと次の場所へ自動で移る。最後の件でも次の場所が開くが、そこには触れない。
- **投票の確定**: ラジオボタンを選んだだけでは確定せず、保存で確定する。成功すると「Thanks for voting!」と出て、右上の XP が増える。全項目スキップの保存では増えない。
- **投票の重み**: 自分の 1 票だけでその場で採否が決まり、場所のデータに反映されることがある。後から誰かが直す前提で投票しない。
- **投票の記録**: ホームの My Contributions → History → Existing Places に、項目ごとの Accept / Reject と採否が出る。表示まで数秒かかる。作業の最後に、意図した投票だけが載っているかを確かめる。
- **自分の提案の結果**: 同じ画面の Filter で Proposed by user を選ぶ。All votes の Rejected には、自分が正しく却下した他人の提案も混ざる。Next と Rows per page は Computer Use では動かなかったので、2 ページ目以降はユーザーに開いてもらう。
- **場所を指定して開く**: 一覧の検索欄に名前を入れ、候補から住所の合うものを選ぶ。候補に出ない場所もあり、その場合は履歴の場所名のリンクから開く。
- **編集フォーム**: レビュー画面の「View/Edit this Place」で「Suggest an Edit」が開き、今の登録値を欄ごとに読める。住所は Address / Cross Street / Locality (City) / Region (State) / Postal Code に分かれている。読むだけなら「Cancel」で閉じ、「Apply」は押さない。
- **Filter**: 種類で絞り込める（Info / Hours / Mislocated / Chains / Categories / Flagged など）。ピン位置を避けるには Info か Hours を選ぶ。結果には他の種類も混ざる。

**未確認**: × の働き（公式の説明にある「該当しない」の可能性があるが、確かめるまで使わない）、保存後に取り消せるか、重複・閉店など Flagged の画面。保存後は取り消せないものとして扱う。
