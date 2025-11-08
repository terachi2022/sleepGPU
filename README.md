# GPU Sleep Script

GPUリソースを指定時間（デフォルト180秒）確保するシンプルなスクリプトシステム。Grid Engine (qsub) 経由でのジョブ投入と直接実行の両方に対応しています。

## 概要

このプロジェクトは、GPUメモリを確保して保持することで、GPUリソースの予約やテストを実現します。主な用途：

- GPUリソースの動作確認
- GPUメモリ使用のテスト
- Grid Engineジョブスケジューリングのテスト
- GPU環境のセットアップ検証

## 必要要件

- Python 3.12以上
- NVIDIA GPU（CUDA対応）
- CUDA 12.x
- `uv`または`conda`（Pythonパッケージマネージャー）
- Grid Engine（qsub経由で実行する場合のみ）

## セットアップ

### オプションA: UV環境（推奨）

#### 1. uvのインストール

まず、Pythonパッケージマネージャー`uv`をインストールします：

```bash
# pipを使用する場合
pip install uv

# または、Homebrewを使用する場合（macOS/Linux）
brew install uv

# または、公式インストールスクリプトを使用する場合
curl -LsSf https://astral.sh/uv/install.sh | sh
```

詳細は[uvの公式ドキュメント](https://docs.astral.sh/uv/getting-started/installation/)を参照してください。

#### 2. 仮想環境のセットアップ

セットアップスクリプトを実行して、UV仮想環境と依存パッケージをインストールします：

```bash
./setup.sh
```

このスクリプトは以下を実行します：
- `sleepGPU`という名前のUV仮想環境を作成
- CuPy（CUDA 12.x用）をインストール
- CUDA利用可能性を検証

### オプションB: Conda環境

#### 1. Condaのインストール

Miniconda または Anaconda がインストールされていることを確認してください：

```bash
# Condaがインストールされているか確認
conda --version
```

インストールされていない場合は、[Miniconda公式サイト](https://docs.conda.io/en/latest/miniconda.html)からインストールしてください。

#### 2. Conda環境のセットアップ

**方法1: セットアップスクリプトを使用（推奨）**

```bash
./setup_conda.sh
```

このスクリプトは以下を実行します：
- `sleepGPU`という名前のConda環境を作成（Python 3.12）
- CuPy（CUDA 12.x用）をインストール
- CUDA利用可能性を検証

**方法2: environment.ymlを使用**

```bash
# environment.ymlから環境を作成
conda env create -f environment.yml

# 環境をアクティベート
conda activate sleepGPU

# CUDAの動作確認
python -c "import cupy; print('CuPy version:', cupy.__version__)"
```

**方法3: 手動セットアップ**

```bash
# Conda環境を作成
conda create -n sleepGPU python=3.12 -y

# 環境をアクティベート
conda activate sleepGPU

# CuPyをインストール
pip install cupy-cuda12x
```

### Grid Engineのインストール（オプション）

qsub経由でジョブを投入する場合は、Grid Engineをインストールします：

```bash
sudo ./install_gridengine.sh
```

**注意**: Ubuntu 24.04ではGrid Engineのパッケージが利用できない可能性があります。その場合は直接実行を推奨します。

## 使用方法

### 方法1: 直接実行（推奨）

最もシンプルな実行方法です：

**UV環境の場合:**

```bash
# UV環境をアクティベート
source .venv/bin/activate

# スクリプトを実行（デフォルト: 180秒、1GB）
python gpu_sleep.py

# 実行時間とメモリサイズをカスタマイズ
python gpu_sleep.py --duration 300 --memory-size 2048
```

**Conda環境の場合:**

```bash
# Conda環境をアクティベート
conda activate sleepGPU

# スクリプトを実行（デフォルト: 180秒、1GB）
python gpu_sleep.py

# 実行時間とメモリサイズをカスタマイズ
python gpu_sleep.py --duration 300 --memory-size 2048
```

**オプション**:
- `--duration`: スリープ時間（秒）、デフォルト180
- `--memory-size`: 割り当てるGPUメモリサイズ（MB）、デフォルト1024

### 方法2: qsub経由で実行

Grid Engineがインストールされている場合：

**UV環境の場合:**

```bash
# ジョブを投入
qsub submit_job.sh

# ジョブステータスを確認
qstat

# ログファイルを確認
cat logs/sleepGPU.<JOB_ID>.out
cat logs/sleepGPU.<JOB_ID>.err
```

**Conda環境の場合:**

```bash
# ジョブを投入（Conda用スクリプト）
qsub submit_job_conda.sh

# ジョブステータスを確認
qstat

# ログファイルを確認
cat logs/sleepGPU.<JOB_ID>.out
cat logs/sleepGPU.<JOB_ID>.err
```

## ログ出力

### 直接実行の場合

標準出力とログファイル（`logs/gpu_sleep.log`）の両方に出力されます：

```
[2024-11-07 10:30:00] GPU Sleep Script Started
[2024-11-07 10:30:00] CUDA Available: True
[2024-11-07 10:30:00] GPU Device: NVIDIA GeForce RTX 3060
[2024-11-07 10:30:00] Allocating 1024MB of GPU memory...
[2024-11-07 10:30:00] GPU memory allocated successfully
[2024-11-07 10:30:00] Sleeping for 180 seconds...
[2024-11-07 10:33:00] Sleep completed
[2024-11-07 10:33:00] Releasing GPU memory...
[2024-11-07 10:33:00] GPU Sleep Script Completed
```

### qsub実行の場合

ログは`logs/`ディレクトリに出力されます：
- `logs/sleepGPU.<JOB_ID>.out` - 標準出力
- `logs/sleepGPU.<JOB_ID>.err` - エラー出力

## GPUメモリ使用の確認

スクリプト実行中に別のターミナルでGPUメモリ使用状況を確認できます：

```bash
nvidia-smi
```

または、リアルタイムで監視：

```bash
watch -n 1 nvidia-smi
```

## プロジェクト構成

```
.
├── gpu_sleep.py           # メインスクリプト
├── submit_job.sh          # qsubジョブ投入スクリプト（UV環境用）
├── submit_job_conda.sh    # qsubジョブ投入スクリプト（Conda環境用）
├── setup.sh               # UV環境セットアップスクリプト
├── setup_conda.sh         # Conda環境セットアップスクリプト
├── environment.yml        # Conda環境定義ファイル
├── install_gridengine.sh  # Grid Engineインストールスクリプト
├── verify_qsub.sh         # qsub実行検証スクリプト
├── logs/                  # ログ出力ディレクトリ
├── .venv/                 # UV仮想環境（setup.sh実行後に作成）
└── README.md              # このファイル
```

## トラブルシューティング

### CUDA initialization error (cudaErrorInitializationError)

**症状**: `CUDA is not available : cudaErrorInitializationError: initialization error`

**原因**: CUDA環境変数が正しく設定されていない、またはCUDAライブラリが見つからない

**解決方法**:

1. **診断スクリプトを実行**:
   ```bash
   ./diagnose_cuda.sh
   ```
   このスクリプトがCUDAの問題を特定します。

2. **CUDA環境変数を設定**（CUDA 12.4の場合）:
   ```bash
   # 一時的に設定
   source setup_cuda_env.sh
   
   # または手動で設定
   export CUDA_HOME=/usr/local/cuda-12.4
   export LD_LIBRARY_PATH=/usr/local/cuda-12.4/lib64:$LD_LIBRARY_PATH
   export PATH=/usr/local/cuda-12.4/bin:$PATH
   ```

3. **永続的に設定**（~/.bashrcに追加）:
   ```bash
   echo 'source /path/to/setup_cuda_env.sh' >> ~/.bashrc
   source ~/.bashrc
   ```

4. **Conda環境の場合**:
   ```bash
   # CUDA環境変数を自動設定するセットアップを使用
   ./setup_conda_with_cuda.sh
   
   # 環境をアクティベート（CUDA環境変数が自動設定される）
   conda activate sleepGPU
   ```

5. **NVIDIAドライバーの確認**:
   ```bash
   nvidia-smi
   ```
   エラーが出る場合は、ドライバーを再読み込み：
   ```bash
   sudo modprobe nvidia
   ```

### CUDA is not available

**症状**: `CUDA is not available. Please check your CUDA installation.`

**原因**: CUDAドライバまたはCUDAツールキットがインストールされていない

**解決方法**:
1. NVIDIAドライバがインストールされているか確認：
   ```bash
   nvidia-smi
   ```
2. CUDAツールキットをインストール：
   ```bash
   # Ubuntu/Debian
   sudo apt install nvidia-cuda-toolkit
   ```
3. システムを再起動

### Failed to allocate GPU memory

**症状**: `Failed to allocate GPU memory: out of memory`

**原因**: GPUメモリが不足している

**解決方法**:
1. 他のGPUプロセスを終了：
   ```bash
   nvidia-smi
   # プロセスIDを確認して終了
   kill <PID>
   ```
2. メモリサイズを減らして実行：
   ```bash
   python gpu_sleep.py --memory-size 512
   ```

### UV environment not found

**症状**: `UV environment 'sleepGPU' not found`

**原因**: セットアップスクリプトが実行されていない

**解決方法**:
```bash
# UV環境の場合
./setup.sh

# Conda環境の場合
./setup_conda.sh
# または
conda env create -f environment.yml
```

### qsub command not found

**症状**: `qsub: command not found`

**原因**: Grid Engineがインストールされていない

**解決方法**:
1. Grid Engineをインストール：
   ```bash
   sudo ./install_gridengine.sh
   ```
2. または、直接実行を使用：
   ```bash
   # UV環境の場合
   source .venv/bin/activate
   python gpu_sleep.py
   
   # Conda環境の場合
   conda activate sleepGPU
   python gpu_sleep.py
   ```

### Permission denied when creating logs directory

**症状**: `Failed to create logs directory: Permission denied`

**原因**: ディレクトリの書き込み権限がない

**解決方法**:
```bash
# logsディレクトリを手動で作成
mkdir -p logs
chmod 755 logs
```

### Grid Engine installation fails on Ubuntu 24.04

**症状**: Grid Engineパッケージが見つからない

**原因**: Ubuntu 24.04ではGrid Engineのパッケージが利用できない可能性がある

**解決方法**:
1. **推奨**: 直接実行を使用
2. 代替案: Slurmなどの他のジョブスケジューラを検討
3. ソースからビルド（高度なユーザー向け）

### CuPy installation fails

**症状**: CuPyのインストール中にエラーが発生

**原因**: CUDA バージョンの不一致

**解決方法**:
1. CUDAバージョンを確認：
   ```bash
   nvcc --version
   ```
2. 適切なCuPyバージョンをインストール：
   ```bash
   # CUDA 11.x の場合
   uv pip install cupy-cuda11x
   
   # CUDA 12.x の場合（デフォルト）
   uv pip install cupy-cuda12x
   ```

## テストと検証

### 自動検証スクリプト

qsub実行の動作確認を自動化するスクリプトが用意されています：

```bash
./verify_qsub.sh
```

このスクリプトは以下を検証します：
- Grid Engineのインストール状態
- qsubコマンドの利用可能性
- submit_job.shの設定（qsubディレクティブ）
- UV環境とgpu_sleep.pyの存在
- テストジョブの投入と実行
- ログファイルの作成と内容

詳細な検証手順については、`TASK_7.3_VERIFICATION.md`を参照してください。

### 手動テスト手順

#### 1. セットアップの確認

**UV環境の場合:**

```bash
# UV環境が作成されているか確認
ls -ld sleepGPU

# CuPyがインストールされているか確認
uv run --env sleepGPU python -c "import cupy; print('CuPy version:', cupy.__version__)"
```

**Conda環境の場合:**

```bash
# Conda環境が作成されているか確認
conda env list | grep sleepGPU

# 環境をアクティベートしてCuPyを確認
conda activate sleepGPU
python -c "import cupy; print('CuPy version:', cupy.__version__)"
```

#### 2. 直接実行のテスト

```bash
# スクリプトを実行
python gpu_sleep.py

# ログディレクトリが作成されたか確認
ls -lh logs/

# ログ内容を確認
cat logs/gpu_sleep.log
```

#### 3. qsub実行のテスト（Grid Engine利用可能な場合）

```bash
# Grid Engineサービスの状態確認
systemctl status gridengine-master
systemctl status gridengine-exec

# ジョブを投入
qsub submit_job.sh

# ジョブステータスを確認
qstat

# ジョブ完了後、ログを確認
ls -lh logs/
cat logs/sleepGPU.*.out
```

## 技術詳細

### 終了コード

- `0`: 正常終了
- `1`: CUDA利用不可
- `2`: GPUメモリ割り当て失敗
- `3`: UV環境未作成
- `4`: logsディレクトリ作成失敗

### リソース要求（qsub）

`submit_job.sh`では以下のリソースを要求します：
- GPU: 1個（h100リソース）
- 仮想メモリ: 100GB
- ジョブ名: sleepGPU

### パフォーマンス

- 起動時間: 約2-3秒
- GPUメモリ使用量: 約1GB（デフォルト）
- CPUメモリ使用量: 約100MB
- CPU使用率: スリープ中はほぼ0%

## ライセンス

このプロジェクトはオープンソースです。

## 貢献

バグ報告や機能リクエストは、Issueを作成してください。

## 参考リンク

- [CuPy Documentation](https://docs.cupy.dev/)
- [UV Documentation](https://docs.astral.sh/uv/)
- [NVIDIA CUDA Documentation](https://docs.nvidia.com/cuda/)
- [Grid Engine Documentation](http://gridscheduler.sourceforge.net/documentation.html)
