# 設計書

## 概要

GPUリソースを180秒間確保するシンプルなスクリプトシステムの設計。主要コンポーネントは以下の通り:

1. **gpu_sleep.py** - GPUメモリを確保・保持するメインスクリプト
2. **submit_job.sh** - qsub用のジョブ投入スクリプト
3. **setup.sh** - UV環境のセットアップスクリプト
4. **install_gridengine.sh** - Grid Engineインストールスクリプト（オプション）

## アーキテクチャ

### システム構成図

```
┌─────────────────────────────────────────────────┐
│                   ユーザー                        │
└────────────┬────────────────────────────────────┘
             │
             ├─── 直接実行 ──→ python gpu_sleep.py
             │                      │
             │                      ↓
             │              ┌──────────────┐
             │              │ GPU Memory   │
             │              │ Allocation   │
             │              └──────────────┘
             │
             └─── qsub実行 ──→ qsub submit_job.sh
                                    │
                                    ↓
                            ┌──────────────┐
                            │ Grid Engine  │
                            │   Scheduler  │
                            └──────┬───────┘
                                   │
                                   ↓
                           UV環境でgpu_sleep.py実行
                                   │
                                   ↓
                           ┌──────────────┐
                           │ GPU Memory   │
                           │ Allocation   │
                           └──────────────┘
```

### 実行フロー

1. **セットアップフェーズ**
   - `setup.sh`を実行してUV環境を構築
   - 必要なPythonパッケージ（CuPy）をインストール
   - CUDA利用可能性を確認

2. **実行フェーズ（直接実行）**
   - `python gpu_sleep.py`を実行
   - logsディレクトリを作成（存在しない場合）
   - GPUメモリを割り当て
   - 180秒間保持
   - メモリを解放して終了

3. **実行フェーズ（qsub経由）**
   - `qsub submit_job.sh`を実行
   - Grid Engineがジョブをスケジュール
   - UV環境内でgpu_sleep.pyを実行
   - ログをlogs/ディレクトリに出力

## コンポーネントと インターフェース

### 1. gpu_sleep.py

**目的**: GPUメモリを180秒間確保・保持するメインスクリプト

**主要機能**:
- CUDAの利用可能性チェック
- GPUメモリの割り当て（約1GB）
- 180秒間のスリープ
- メモリの解放
- ログ出力（開始時刻、終了時刻、ステータス）

**インターフェース**:
```python
# コマンドライン引数
# --duration: スリープ時間（秒）、デフォルト180
# --memory-size: 割り当てるメモリサイズ（MB）、デフォルト1024

# 戻り値
# 0: 正常終了
# 1: CUDA利用不可
# 2: GPUメモリ割り当て失敗
```

**依存関係**:
- cupy-cuda12x（CUDA 12.x用のCuPy）
- Python 3.12

### 2. submit_job.sh

**目的**: Grid Engine経由でジョブを投入するシェルスクリプト

**qsubディレクティブ**:
```bash
#$ -S /bin/bash           # シェル指定
#$ -l h100=1,s_vmem=100G  # リソース要求（GPU 1個、メモリ100GB）
#$ -N sleepGPU            # ジョブ名
#$ -cwd                   # 現在のディレクトリで実行
#$ -e logs/$JOB_NAME.$JOB_ID.err  # エラー出力
#$ -o logs/$JOB_NAME.$JOB_ID.out  # 標準出力
```

**実行内容**:
1. logsディレクトリの作成
2. UV環境のアクティベート
3. gpu_sleep.pyの実行

### 3. setup.sh

**目的**: UV仮想環境のセットアップと依存関係のインストール

**処理フロー**:
1. uvコマンドの存在確認
2. sleepGPU仮想環境の作成（存在しない場合）
3. CuPyのインストール
4. CUDA利用可能性の検証
5. セットアップ完了メッセージの表示

**エラーハンドリング**:
- uvが未インストールの場合: インストール手順を表示
- CUDA未検出の場合: 警告を表示して続行
- 仮想環境作成失敗: エラーメッセージを表示して終了

### 4. install_gridengine.sh（オプション）

**目的**: Ubuntu 24.04にGrid Engineをインストール

**処理フロー**:
1. システムパッケージの更新
2. Grid Engine関連パッケージのインストール
   - gridengine-master
   - gridengine-exec
   - gridengine-client
3. シングルノード構成の設定
4. サービスの起動と有効化
5. qsubコマンドの動作確認

**注意事項**:
- Ubuntu 24.04ではGrid Engineのパッケージが利用できない可能性がある
- その場合は、ソースからのビルドまたは代替手段（Slurm等）を検討
- インストールが困難な場合は直接実行を推奨

## データモデル

### ログ出力形式

```
[YYYY-MM-DD HH:MM:SS] GPU Sleep Script Started
[YYYY-MM-DD HH:MM:SS] CUDA Available: True/False
[YYYY-MM-DD HH:MM:SS] GPU Device: <device_name>
[YYYY-MM-DD HH:MM:SS] Allocating <size>MB of GPU memory...
[YYYY-MM-DD HH:MM:SS] GPU memory allocated successfully
[YYYY-MM-DD HH:MM:SS] Sleeping for 180 seconds...
[YYYY-MM-DD HH:MM:SS] Sleep completed
[YYYY-MM-DD HH:MM:SS] Releasing GPU memory...
[YYYY-MM-DD HH:MM:SS] GPU Sleep Script Completed
```

### 環境変数

- `CUDA_VISIBLE_DEVICES`: 使用するGPUデバイスの指定（オプション）
- `JOB_NAME`: qsubによって設定されるジョブ名
- `JOB_ID`: qsubによって設定されるジョブID

## エラーハンドリング

### エラーケースと対応

1. **CUDA未検出**
   - エラーメッセージ: "CUDA is not available. Please check your CUDA installation."
   - 終了コード: 1
   - 対応: CUDA/ドライバのインストール確認を促す

2. **GPUメモリ割り当て失敗**
   - エラーメッセージ: "Failed to allocate GPU memory: <error_details>"
   - 終了コード: 2
   - 対応: メモリサイズを減らして再試行を促す

3. **UV環境未作成**
   - エラーメッセージ: "UV environment 'sleepGPU' not found. Please run setup.sh first."
   - 終了コード: 3
   - 対応: setup.shの実行を促す

4. **qsub未インストール**
   - エラーメッセージ: "qsub command not found. Please install Grid Engine or run the script directly."
   - 終了コード: 127
   - 対応: Grid Engineのインストールまたは直接実行を促す

5. **logsディレクトリ作成失敗**
   - エラーメッセージ: "Failed to create logs directory: <error_details>"
   - 終了コード: 4
   - 対応: ディレクトリの書き込み権限を確認

## テスト戦略

### 単体テスト

1. **gpu_sleep.pyのテスト**
   - CUDA利用可能性チェックの動作確認
   - GPUメモリ割り当て・解放の動作確認
   - ログ出力の形式確認
   - エラーハンドリングの動作確認

2. **setup.shのテスト**
   - UV環境作成の動作確認
   - パッケージインストールの動作確認
   - 既存環境の検出動作確認

### 統合テスト

1. **直接実行テスト**
   - `python gpu_sleep.py`の実行
   - logsディレクトリの自動作成確認
   - 180秒間の実行確認
   - ログファイルの内容確認

2. **qsub実行テスト（Grid Engine利用可能な場合）**
   - `qsub submit_job.sh`の実行
   - ジョブのスケジューリング確認
   - ログファイルの出力確認
   - ジョブの正常完了確認

### 動作確認手順

1. **セットアップ確認**
   ```bash
   ./setup.sh
   # UV環境が作成され、CuPyがインストールされることを確認
   ```

2. **直接実行確認**
   ```bash
   source .venv/bin/activate  # UV環境をアクティベート
   python gpu_sleep.py
   # 180秒間実行され、ログが出力されることを確認
   ```

3. **qsub実行確認（Grid Engine利用可能な場合）**
   ```bash
   qsub submit_job.sh
   # ジョブが投入され、logs/ディレクトリにログが出力されることを確認
   ```

4. **GPUメモリ使用確認**
   ```bash
   # 別ターミナルで実行中にGPUメモリ使用状況を確認
   nvidia-smi
   # GPUメモリが約1GB使用されていることを確認
   ```

## 実装上の注意事項

### CuPy vs PyTorch

GPUメモリ割り当てには**CuPy**を使用する理由:
- 軽量で依存関係が少ない
- GPUメモリの直接制御が容易
- PyTorchよりもインストールサイズが小さい

### Grid Engineの代替案

Ubuntu 24.04でGrid Engineのインストールが困難な場合の代替案:
1. **直接実行**: 最もシンプルで推奨
2. **systemdタイマー**: 定期実行が必要な場合
3. **Slurm**: より現代的なジョブスケジューラ
4. **Docker**: コンテナ化して実行

### メモリサイズの調整

デフォルトは1GB（1024MB）だが、以下の理由で調整可能:
- RTX 3060のVRAMは6GB
- 他のプロセスとの共存を考慮
- コマンドライン引数で変更可能

## セキュリティ考慮事項

1. **権限管理**
   - スクリプトは一般ユーザー権限で実行可能
   - sudoは不要（Grid Engineインストール時を除く）

2. **リソース制限**
   - GPUメモリ使用量は制限可能
   - 実行時間は180秒に固定（変更可能）

3. **ログファイル**
   - 機密情報は含まれない
   - ログディレクトリの権限は適切に設定

## パフォーマンス考慮事項

1. **起動時間**
   - CuPyのインポート: 約1-2秒
   - GPUメモリ割り当て: 約0.1秒
   - 合計起動時間: 約2-3秒

2. **メモリ使用量**
   - GPU: 約1GB（デフォルト）
   - CPU: 約100MB（Pythonプロセス）

3. **CPU使用率**
   - スリープ中はほぼ0%
   - GPUも計算を行わないため使用率は低い
