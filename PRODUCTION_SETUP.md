# Production Environment Setup Guide

本番環境でのセットアップガイド（CUDA 12.4対応）

## 前提条件

- CUDA 12.4が`/usr/local/cuda-12.4`にインストールされている
- NVIDIAドライバーがインストールされている
- Conda（Miniconda/Anaconda）がインストールされている

## セットアップ手順

### 1. CUDA環境の確認

```bash
# NVIDIAドライバーの確認
nvidia-smi

# CUDAのバージョン確認
ls -la /usr/local/cuda-12.4/

# 診断スクリプトを実行（推奨）
./diagnose_cuda.sh
```

### 2. Conda環境のセットアップ

**オプションA: CUDA環境変数を自動設定（推奨）**

```bash
# CUDA 12.4用の環境変数を自動設定するセットアップ
./setup_conda_with_cuda.sh
```

このスクリプトは：
- Conda環境を作成
- CuPyをインストール
- 環境アクティベート時にCUDA環境変数を自動設定

**オプションB: 標準セットアップ + 手動設定**

```bash
# 標準セットアップ
./setup_conda.sh

# CUDA環境変数を手動設定
source setup_cuda_env.sh
```

### 3. 環境のアクティベート

```bash
conda activate sleepGPU
```

CUDA環境変数が自動設定されます（setup_conda_with_cuda.shを使用した場合）。

### 4. 動作確認

```bash
# 短時間テスト（10秒、512MB）
python gpu_sleep.py --duration 10 --memory-size 512

# または、CUDA環境変数を確実に設定して実行
./run_with_cuda.sh --duration 10 --memory-size 512
```

## トラブルシューティング

### cudaErrorInitializationError が発生する場合

**症状**:
```
CUDA is not available : cudaErrorInitializationError: initialization error
```

**原因**: CUDA環境変数が設定されていない

**解決方法**:

1. **診断スクリプトで問題を特定**:
   ```bash
   ./diagnose_cuda.sh
   ```

2. **CUDA環境変数を設定**:
   ```bash
   # 現在のシェルで設定
   source setup_cuda_env.sh
   
   # または手動で設定
   export CUDA_HOME=/usr/local/cuda-12.4
   export LD_LIBRARY_PATH=/usr/local/cuda-12.4/lib64:$LD_LIBRARY_PATH
   export PATH=/usr/local/cuda-12.4/bin:$PATH
   ```

3. **再度実行**:
   ```bash
   conda activate sleepGPU
   python gpu_sleep.py --duration 10 --memory-size 512
   ```

4. **永続的に設定**（推奨）:
   ```bash
   # ~/.bashrcに追加
   echo 'export CUDA_HOME=/usr/local/cuda-12.4' >> ~/.bashrc
   echo 'export LD_LIBRARY_PATH=/usr/local/cuda-12.4/lib64:$LD_LIBRARY_PATH' >> ~/.bashrc
   echo 'export PATH=/usr/local/cuda-12.4/bin:$PATH' >> ~/.bashrc
   
   # 設定を反映
   source ~/.bashrc
   ```

### NVIDIAドライバーの問題

**症状**: `nvidia-smi`が動作しない

**解決方法**:
```bash
# カーネルモジュールを再読み込み
sudo modprobe nvidia

# ドライバーの状態確認
lsmod | grep nvidia

# デバイスファイルの確認
ls -l /dev/nvidia*
```

### 権限の問題

**症状**: `/dev/nvidia0: Permission denied`

**解決方法**:
```bash
# ユーザーをvideoグループに追加
sudo usermod -a -G video $USER

# ログアウト・ログインして反映
```

## Grid Engine経由での実行

### ジョブ投入

```bash
# Conda環境用のジョブスクリプトを使用
qsub submit_job_conda.sh

# ジョブステータス確認
qstat

# ログ確認
cat logs/sleepGPU.*.out
```

### submit_job_conda.shのカスタマイズ

CUDAパスが異なる場合は、`submit_job_conda.sh`内の以下の行を編集：

```bash
CUDA_PATH="/usr/local/cuda-12.4"  # ← 実際のパスに変更
```

## 本番運用のベストプラクティス

### 1. 環境変数の永続化

```bash
# ~/.bashrcに追加（全ユーザー共通の場合は/etc/profile.d/に配置）
cat >> ~/.bashrc << 'EOF'
# CUDA 12.4 Environment
export CUDA_HOME=/usr/local/cuda-12.4
export LD_LIBRARY_PATH=/usr/local/cuda-12.4/lib64:$LD_LIBRARY_PATH
export PATH=/usr/local/cuda-12.4/bin:$PATH
EOF
```

### 2. Conda環境の自動アクティベート

Grid Engineジョブの場合、`submit_job_conda.sh`が自動的に環境をアクティベートします。

### 3. ログの管理

```bash
# ログディレクトリのサイズ確認
du -sh logs/

# 古いログの削除（30日以上前）
find logs/ -name "*.out" -mtime +30 -delete
find logs/ -name "*.err" -mtime +30 -delete
```

### 4. モニタリング

```bash
# GPU使用状況のリアルタイム監視
watch -n 1 nvidia-smi

# ジョブの監視
watch -n 5 qstat
```

## よくある質問

### Q: CUDAのバージョンが12.4以外の場合は？

A: 以下のファイルでCUDAパスを更新してください：
- `setup_cuda_env.sh`
- `setup_conda_with_cuda.sh`
- `submit_job_conda.sh`
- `run_with_cuda.sh`

### Q: 複数のCUDAバージョンがインストールされている場合は？

A: 使用したいバージョンのパスを環境変数に設定してください。例：
```bash
export CUDA_HOME=/usr/local/cuda-12.4  # 使用するバージョン
```

### Q: Conda環境を削除したい場合は？

A:
```bash
conda deactivate
conda env remove -n sleepGPU
```

### Q: 本番環境でテストする際の推奨設定は？

A: まず短時間・小メモリでテスト：
```bash
python gpu_sleep.py --duration 10 --memory-size 512
```

問題なければ、徐々に増やしていきます。

## サポート

問題が解決しない場合：

1. `diagnose_cuda.sh`の出力を確認
2. `nvidia-smi`の出力を確認
3. `/var/log/syslog`でNVIDIA関連のエラーを確認
4. GitHubのIssueで報告

## 参考リンク

- [NVIDIA CUDA Installation Guide](https://docs.nvidia.com/cuda/cuda-installation-guide-linux/)
- [CuPy Installation Guide](https://docs.cupy.dev/en/stable/install.html)
- [Conda Environment Management](https://docs.conda.io/projects/conda/en/latest/user-guide/tasks/manage-environments.html)
