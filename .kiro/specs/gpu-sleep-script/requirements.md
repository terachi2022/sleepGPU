# 要件定義書

## 概要

GPUリソースを180秒間確保するシンプルなスクリプトシステム。Grid Engine (qsub) 経由でジョブを投入し、GPUメモリを確保して保持することで、GPUリソースの予約を実現する。qsubのインストールが困難な場合は、直接実行可能なスクリプトとして動作する。

## 用語集

- **GPU Sleep Script**: GPUメモリを確保して指定時間保持するPythonスクリプト
- **qsub Script**: Grid Engineにジョブを投入するためのシェルスクリプト
- **UV Environment**: Pythonパッケージマネージャー`uv`で管理される仮想環境
- **CUDA**: NVIDIA GPUで並列計算を行うためのプラットフォーム
- **Grid Engine**: ジョブスケジューリングシステム

## 要件

### 要件 1

**ユーザーストーリー:** 開発者として、GPUリソースを180秒間確保するスクリプトを実行したい。これにより、GPU使用のテストやリソース予約ができる。

#### 受け入れ基準

1. WHEN GPU Sleep Scriptが実行される時、THE GPU Sleep Script SHALL 180秒間GPUメモリを割り当てる
2. WHILE GPU Sleep Scriptが実行中である間、THE GPU Sleep Script SHALL 割り当てたGPUメモリを解放せずに保持する
3. WHEN 180秒が経過した時、THE GPU Sleep Script SHALL GPUメモリを解放して正常終了する
4. THE GPU Sleep Script SHALL 開始時刻、終了時刻、GPU割り当て状況を標準出力にログ出力する
5. IF GPUメモリの割り当てが失敗した場合、THEN THE GPU Sleep Script SHALL エラーメッセージをログ出力し、非ゼロのステータスコードで終了する

### 要件 2

**ユーザーストーリー:** 開発者として、qsub経由でGPUジョブを投入したい。これにより、Grid Engine環境でGPUリソースを管理できる。

#### 受け入れ基準

1. THE qsub Script SHALL シェルインタプリタとしてbashを指定する
2. THE qsub Script SHALL 1つのGPUと100GBの仮想メモリを要求する
3. THE qsub Script SHALL ジョブ名を"sleepGPU"に設定する
4. THE qsub Script SHALL 現在の作業ディレクトリで実行する
5. THE qsub Script SHALL 標準エラー出力をlogs/$JOB_NAME.$JOB_ID.errにリダイレクトする
6. THE qsub Script SHALL 標準出力をlogs/$JOB_NAME.$JOB_ID.outにリダイレクトする
7. WHEN qsub Scriptが投入された時、THE qsub Script SHALL UV Environment内でGPU Sleep Scriptを実行する

### 要件 3

**ユーザーストーリー:** 開発者として、Grid Engineがインストールされていない環境でもスクリプトを実行したい。これにより、環境に依存せずテストができる。

#### 受け入れ基準

1. THE GPU Sleep Script SHALL qsubなしで直接実行可能である
2. WHEN 直接実行された時、THE GPU Sleep Script SHALL logsディレクトリが存在しない場合は作成する
3. WHEN 直接実行された時、THE GPU Sleep Script SHALL コンソールとログファイルの両方に出力する
4. THE GPU Sleep Script SHALL CUDAの利用可能性を検出してステータスを報告する

### 要件 4

**ユーザーストーリー:** 開発者として、UV仮想環境を自動的にセットアップしたい。これにより、依存関係の管理が簡単になる。

#### 受け入れ基準

1. THE Setup Script SHALL "sleepGPU"という名前のUV仮想環境を作成する
2. THE Setup Script SHALL GPUメモリ割り当てに必要なPythonパッケージ（PyTorchまたはCuPy）をインストールする
3. THE Setup Script SHALL 環境内でCUDAの利用可能性を検証する
4. IF UV Environmentが既に存在する場合、THEN THE Setup Script SHALL 作成をスキップして既存の環境を使用する

### 要件 5

**ユーザーストーリー:** 開発者として、Grid Engineのインストールと設定を行いたい。これにより、qsub経由でジョブを投入できる。

#### 受け入れ基準

1. WHERE Grid Engineのインストールが必要な場合、THE Installation Script SHALL Ubuntu 24.04にGrid Engineをインストールする
2. THE Installation Script SHALL シングルノード動作用にGrid Engineを設定する
3. THE Installation Script SHALL インストール後にqsubコマンドが利用可能であることを検証する
4. IF Grid Engineのインストールが失敗した場合、THEN THE Installation Script SHALL 明確なエラーメッセージとフォールバック手順を提供する
