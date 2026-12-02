# 第7回 解答

## 演習

<!-- アカウント ID・メールアドレス・トークン・パスワード・画面の URL は書かないでください。`aws sts get-caller-identity` の `Arn` にはメールアドレスが含まれるので貼りません。plan は、problem.md の STEP 3 の手順 5 のコマンド（`terraform show -no-color day7.tfplan | sed ...`）の結果から貼ります。終わらなかった STEP は、空欄のままでかまいません。 -->

- STEP 3 の plan の最後の行：`Plan: 36 to add, 0 to change, 0 to destroy.`
- STEP 3 の plan のうち、`aws_lambda_function.chat` のブロック（`# aws_lambda_function.chat will be created` の行から、対応する `}` まで）：

```text
  # aws_lambda_function.chat will be created
  + resource "aws_lambda_function" "chat" {
      + architectures                  = (known after apply)
      + arn                            = (known after apply)
      + code_sha256                    = (known after apply)
      + filename                       = "./.build/chat_lambda.zip"
      + function_name                  = "simplechat-chat"
      + handler                        = "index.lambda_handler"
      + id                             = (known after apply)
      + invoke_arn                     = (known after apply)
      + last_modified                  = (known after apply)
      + memory_size                    = 128
      + package_type                   = "Zip"
      + publish                        = false
      + qualified_arn                  = (known after apply)
      + qualified_invoke_arn           = (known after apply)
      + region                         = "us-east-1"
      + reserved_concurrent_executions = -1
      + response_streaming_invoke_arn  = (known after apply)
      + role                           = (known after apply)
      + runtime                        = "python3.14"
      + signing_job_arn                = (known after apply)
      + signing_profile_version_arn    = (known after apply)
      + skip_destroy                   = false
      + source_code_hash               = "wLaoooYIl62rRhr3LpcUN2ME5TSAPDCbkJJ6kz9TmP8="
      + source_code_size               = (known after apply)
      + tags_all                       = {
          + "Environment" = "Dev"
          + "ManagedBy"   = "Terraform"
          + "Project"     = "simplechat"
        }
      + timeout                        = 30
      + version                        = (known after apply)

      + environment {
          + variables = {
              + "MODEL_ID"                = "us.amazon.nova-lite-v1:0"
              + "SHARED_BEDROCK_ROLE_ARN" = "arn:aws:iam::<ACCOUNT_ID>:role/simplechat-shared-bedrock"
            }
        }

      + ephemeral_storage (known after apply)

      + logging_config (known after apply)

      + tracing_config (known after apply)
    }
```

- STEP 4 の apply の最後の行：`Apply complete! Resources: 36 added, 0 changed, 0 destroyed.`
- STEP 4 の `cloudfront_distribution_id`：`E1KZY96P17DMFO`
- STEP 5 のログイン前の API の結果（`curl` の 1 行目）：`HTTP/1.1 401 Unauthorized`
- STEP 5 の Lambda のログ（STEP 5 の手順 7 のコマンドで表示された行）：

```text
2026-12-02T15:25:46.284000+00:00 2026/12/02/[$LATEST]dd1f3654ba1b41bb83c29b76d572b63d Using model: us.amazon.nova-lite-v1:0
2026-12-02T15:25:47.225000+00:00 2026/12/02/[$LATEST]dd1f3654ba1b41bb83c29b76d572b63d Bedrock response: {"output": {"message": {"content": [{"text": "こんにちは！今日はどんなことをお手伝いできるでしょうか？何か質問や話したいことがあれば、遠慮なく教えてくださいね。楽しくお話しましょう！"}], "role": "assistant"}}, "stopReason": "end_turn", "usage": {"inputTokens": 2, "outputTokens": 36, "totalTokens": 38, "cacheReadInputTokenCount": 0, "cacheWriteInputTokenCount": 0}}
2026-12-02T15:25:47.245000+00:00 2026/12/02/[$LATEST]dd1f3654ba1b41bb83c29b76d572b63d REPORT RequestId: 450c1bbe-698c-445e-9835-a0603ba321ee Duration: 2856.30 ms    Billed Duration: 3268 ms     Memory Size: 128 MB     Max Memory Used: 90 MB  Init Duration: 411.25 ms
2026-12-02T15:26:28.271000+00:00 2026/12/02/[$LATEST]dd1f3654ba1b41bb83c29b76d572b63d Using model: us.amazon.nova-lite-v1:0
2026-12-02T15:26:29.157000+00:00 2026/12/02/[$LATEST]dd1f3654ba1b41bb83c29b76d572b63d Bedrock response: {"output": {"message": {"content": [{"text": "こんにちは！僕の名前はAssistantです。ユーザーのお手伝いができるよう、ここにいます。何か質問や話題があれば、何でもどうぞ。あなたのお話を楽しみにしていますよ！"}], "role": "assistant"}}, "stopReason": "end_turn", "usage": {"inputTokens": 48, "outputTokens": 44, "totalTokens": 92, "cacheReadInputTokenCount": 0, "cacheWriteInputTokenCount": 0}}
2026-12-02T15:26:29.164000+00:00 2026/12/02/[$LATEST]dd1f3654ba1b41bb83c29b76d572b63d REPORT RequestId: 8d31ec1b-70bc-4017-b0b6-31184a9d4b2e Duration: 892.83 ms     Billed Duration: 893 ms      Memory Size: 128 MB     Max Memory Used: 90 MB
```

- 気づき・疑問：実行先を `us-east-1` に設定し、CloudFront、Cognito のユーザープールとユーザー、Lambda が新規作成されることを確認した。Lambda の `bedrock:InvokeModel` と `bedrock:InvokeModelWithResponseStream` はリソース `*` に対して許可され、`sts:AssumeRole` の対象は共有の Bedrock 用ロールに限定されていた。STEP 3 のコマンド実行と plan の確認には Codex を使用した。

  ログインせずに API を呼ぶと `401` が返り、ログインして質問すると Nova Lite から回答が返った。Lambda のログでは、1 回目が入力 2・出力 36 トークン、2 回目が入力 48・出力 44 トークンだった。Lambda の実行時間は 1 回目が 2,856.30 ms、2 回目が 892.83 ms で、1 回目には初期化時間 411.25 ms も記録されていた。

  Git Bash ではロググループ名が Windows のパスに変換されていたため、`MSYS2_ARG_CONV_EXCL=/aws/lambda/` を付けて取得した。STEP 5 では API の応答と Lambda ログを自分で確認し、ログ取得エラーの原因の特定と記録の整理に Codex を使用した。

  Lambda は会話履歴も Bedrock に送っている。会話履歴の長さが入力トークン数や応答時間にどの程度影響するのか、同じ質問を履歴ありと履歴なしで送って比べてみたい。

## 宿題

<!-- 基礎・実装・発展1・発展2の順に進め、できたところまで書いて提出します。 -->

- どこまで進んだか：発展1（手順 1 の Gemini API 疎通確認まで）
- やったこと：初回デプロイを完了し、アプリのログインと回答、未認証 API の応答、Lambda のログを確認した。Terraform の state を読み、Nova Lite の推論料金を試算した。実装では会話履歴の上限を変更して動作を試し、上限を元に戻した。発展1では Git Bash から Gemini API に接続した。
- 基礎の記録（動作・公開範囲・構成・月額試算。実装・発展1・発展2 は下の欄に書きます）：

  **動作**

  ログイン後に送った 2 回の質問に、Amazon Nova Lite（`us.amazon.nova-lite-v1:0`）から回答が返った。時刻は Bedrock 応答のログを日本時間に直したもので、実行時間は Lambda の `REPORT` の `Duration` を使った。

  | Bedrock 応答の時刻（JST） | 入力トークン | 出力トークン | Lambda の実行時間 |
  |---|---:|---:|---:|
  | 2026-12-03 00:25:47.225 | 2 | 36 | 2,856.30 ms |
  | 2026-12-03 00:26:29.157 | 48 | 44 | 892.83 ms |

  **公開範囲**

  CloudFront の URL を知っていれば、誰でもログイン画面を開ける。静的ファイルを置く S3 バケットは公開アクセスをブロックし、CloudFront 経由で配信する。チャットの `POST /chat` に質問を送るには Cognito の有効なトークンが必要で、トークンを付けずに呼ぶと `401 Unauthorized` が返った。Cognito のセルフサインアップは無効で、`allowed_emails` に設定して作成したユーザーがサインインできる。

  **構成**

  | 役割 | AWS のリソース |
  |---|---|
  | 画面の配信 | CloudFront の `aws_cloudfront_distribution.website` |
  | 画面ファイルの保存 | S3 の `aws_s3_bucket.website` と `aws_s3_object` の各オブジェクト |
  | 利用者の認証 | Cognito の `aws_cognito_user_pool.chatbot`、`aws_cognito_user_pool_client.chatbot`、`aws_cognito_user.allowed[0]` |
  | API の入口 | API Gateway の `aws_api_gateway_rest_api.chatbot`、`aws_api_gateway_method.chat_post`、`aws_api_gateway_authorizer.cognito` |
  | リクエストの処理 | Lambda の `aws_lambda_function.chat` |
  | 回答の生成 | Lambda から呼び出す Amazon Bedrock の推論プロファイル `us.amazon.nova-lite-v1:0` |
  | 実行ログ | CloudWatch Logs の `aws_cloudwatch_log_group.chat_lambda` |
  | Terraform state の保存 | STEP 2 で作成した state 用 S3 バケット |

  **推論の月額試算**

  100 人が 1 日 10 回、月 20 日使うと仮定し、月 20,000 回とする。ログ 2 件の平均は 1 回あたり入力 25 トークン、出力 40 トークン。2026 年 12 月 3 日に確認した `us-east-1` の Amazon Nova Lite のオンデマンド単価は、1,000 トークンあたり入力 0.00006 USD、出力 0.00024 USD。[Amazon Bedrock の料金](https://aws.amazon.com/bedrock/pricing/) [AWS の公開料金表（us-east-1）](https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/AmazonBedrock/current/us-east-1/index.json)

  `20,000 × (25 ÷ 1,000 × 0.00006 + 40 ÷ 1,000 × 0.00024) = 0.222 USD/月`

  これは無料利用枠やクレジットの適用前の Bedrock 推論料金。Lambda、API Gateway、CloudFront、S3、CloudWatch Logs などは、リクエスト数、保存量、転送量に応じて別に見積もる。

- AI ツールを使った箇所と、自分で確かめた範囲：アプリにログインして回答を受け取り、未認証時の `401` と Lambda のログを自分で確認した。Codex を使って、Terraform の plan と state の確認、AWS の公開単価の照合、月額試算と記録の整理を行った。実装では Codex を使ってコード変更、再デプロイ、元の版への復帰と確認を行った。履歴を短くした版の質問と回答はチャット画面で自分で確認した。発展1では Codex が作成したスクリプトを Git Bash で実行し、Gemini の回答を自分で確認した。
- 気づき・疑問：2 回の実測でも入力トークン数に差があり、今回の平均を使った試算は長い会話が増えると変わる。モデルに渡す履歴を短くしたとき、入力トークン数をどれだけ減らせるかと、以前の発言を踏まえて答えられるかを確かめたい。

### 実装 の記録

<!-- 実装まで進んだら書きます。 -->

- 変更したところと理由：`simplechat/lambda/index.py` の `MAX_HISTORY_MESSAGES` を `20` から `2` に変更した。Bedrock に送る履歴を直近の 1 往復に絞ったとき、以前に伝えた内容を踏まえて回答できるかを確かめるため。
- plan の差分（最後の行と、変わるリソース）：`Plan: 0 to add, 1 to change, 0 to destroy.`。更新は `aws_lambda_function.chat` の `source_code_hash` の 1 件だった。適用結果は `Apply complete! Resources: 0 added, 1 changed, 0 destroyed.`。
- 変更の前後の結果（同じ質問での違い）：変更後は、最初に架空のペットの名前が「こむぎ」だと伝え、次に「1＋2 は？」と聞いた。最後に「最初に伝えたペットの名前は？」と聞くと、「最初に伝えたペットの名前は記憶しておりません」と返った。このとき Bedrock に渡した履歴は直前の計算の質問と回答の 2 件で、最初のやりとりは画面に表示されていた。変更前の上限 20 件では最初のやりとりも入力に含まれる。同じ質問での変更前の回答と入力トークン数は未計測。
- 戻し方と、戻した結果：`MAX_HISTORY_MESSAGES` を `20` に戻し、`simplechat/terraform` で `terraform plan -out=day7-history-rollback.tfplan` を実行した。`Plan: 0 to add, 1 to change, 0 to destroy.` で Lambda のコード更新だけであることを確認してから、保存した計画を適用した。適用結果は `Apply complete! Resources: 0 added, 1 changed, 0 destroyed.` で、稼働中の Lambda が元のコードに戻ったことを確認した。

### 発展1 の記録

<!-- 発展1 まで進んだら書きます。API キーは書きません。 -->

- 接続先と、使ったモデル：Google Gemini API の `generateContent` に Git Bash から接続した。モデルは `gemini-3.5-flash-lite`。
- API の仕様（認証・リクエストとレスポンスの形）：HTTPS の POST リクエストに `x-goog-api-key` ヘッダーを付ける。JSON の `contents[].parts[].text` で質問を送り、`candidates[0].content.parts[0].text` で回答、`usageMetadata` でトークン数を確認した。
- API キーの渡し方：`simplechat/scripts/test-gemini.sh` の非表示入力でキーを受け取り、標準入力経由で curl の認証ヘッダーに渡した。
- 観測した失敗と、その原因・修正の根拠：最初は JSON 本文を Git Bash から curl の引数で渡したところ、入力の文字が崩れているという英語の応答が返った。本文を UTF-8 の一時ファイルに書き、curl の `--data-binary @ファイル名` で送ると日本語の質問が通った。
- 動作の結果（Lambda のログなど）：Git Bash から「桃太郎の話を3行で教えて」を送り、桃太郎が犬・猿・キジと鬼退治をする日本語の回答が返った。`modelVersion` は `gemini-3.5-flash-lite`、`finishReason` は `STOP`。入力 9、出力 46、合計 55 トークンだった。
- 元に戻した結果（発展2 に進む場合。plan の最後の行と、ログの `Using model:`）：実装欄に記録した Lambda 1 件の更新を適用した後、AWS CLI から Lambda に短い確認リクエストを送り、ステータス 200 と回答を得た。実行ログで `Using model: us.amazon.nova-lite-v1:0` を確認した。

### 発展2 の記録

<!-- 発展2 まで進んだら書きます。plan やログは、必要な部分を貼り付けてかまいません（アカウント ID・メールアドレスは伏せます。plan は STEP 3 の手順 5 のコマンドの結果から貼ります）。 -->

- 2-1 判断の基準（Green を出す前に決めたもの）：
- 2-1 Green の変更：
- 2-1 各段階の plan の最後の行（エイリアス化・カナリア・切り替え・切り戻し）：
- 2-1 カナリアの結果（バージョンごとの回数、ログで見た違い）：
- 2-1 切り替えたか、切り戻したか、その理由：
- 2-1 切り戻しにかかった時間：
- 2-1 Terraform を通さずに切り戻したときの plan と、どちらにそろえたか：
- 2-2 使った AI と、指示（貼り付け）：
- 2-2 ① デプロイの報告と、自分の判断：
- 2-2 ② カナリアの状況の報告と、自分の判断：
- 2-2 ③ 切り替えの報告と、自分の判断：
- 2-2 AI の誤り・ルールに反した動き、自分で行った 2-1 との違い：

## 片付け

<!-- 宿題まで書き終え、もう AWS を使わないと決めたときに片付けて、この欄を書いて push します。
     期限を過ぎても発展を続ける場合は「後で行う」を選んで予定の時期を書き、片付けたらこの欄を書き直して push します。 -->

- 片付けの状況：済（2026 年 12 月 3 日）
- `terraform destroy` の最後の行（保存した削除計画を `terraform apply` で適用）：`Apply complete! Resources: 0 added, 0 changed, 36 destroyed.`
- state 用のバケットの削除（`delete-state-bucket.sh` の最後の行。バケット名に含まれるアカウント ID は伏せます）：`バケット simplechat-tfstate-<ACCOUNT_ID>-us-east-1 を削除しました。`
- 削除後の確認：AWS CLI で、対象の S3 バケット、CloudFront、Lambda、API Gateway、Cognito、CloudWatch Logs が削除されていることを確認した。
- Gemini 用シークレット：片付け後に `us-east-1` の AWS Secrets Manager を確認し、`simplechat/gemini-api-key` の削除対象は 0 件だった。
