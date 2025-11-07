#!/usr/bin/env python3
"""
GPU Sleep Script - GPUメモリを確保して指定時間保持するスクリプト
"""

import argparse
import logging
import sys
import time
from datetime import datetime
from pathlib import Path


def setup_logging():
    """ログ出力の設定"""
    logging.basicConfig(
        level=logging.INFO,
        format='[%(asctime)s] %(message)s',
        datefmt='%Y-%m-%d %H:%M:%S',
        handlers=[
            logging.StreamHandler(sys.stdout)
        ]
    )
    return logging.getLogger(__name__)


def parse_arguments():
    """コマンドライン引数の解析"""
    parser = argparse.ArgumentParser(
        description='GPUメモリを確保して指定時間保持するスクリプト'
    )
    parser.add_argument(
        '--duration',
        type=int,
        default=180,
        help='スリープ時間（秒）、デフォルト: 180'
    )
    parser.add_argument(
        '--memory-size',
        type=int,
        default=1024,
        help='割り当てるメモリサイズ（MB）、デフォルト: 1024'
    )
    return parser.parse_args()


def ensure_logs_directory(logger):
    """logsディレクトリの作成"""
    logs_dir = Path('logs')
    if not logs_dir.exists():
        try:
            logs_dir.mkdir(parents=True, exist_ok=True)
            logger.info(f'Created logs directory: {logs_dir.absolute()}')
        except Exception as e:
            logger.error(f'Failed to create logs directory: {e}')
            sys.exit(4)


def check_cuda_availability(logger):
    """CUDA利用可能性のチェック"""
    try:
        import cupy as cp
        
        if not cp.cuda.is_available():
            logger.error('CUDA is not available. Please check your CUDA installation.')
            sys.exit(1)
        
        logger.info(f'CUDA Available: True')
        
        # GPUデバイス名の取得
        device = cp.cuda.Device()
        device_name = device.compute_capability
        logger.info(f'GPU Device: CUDA Device {device.id} (Compute Capability: {device_name})')
        
        return cp
    except ImportError:
        logger.error('CuPy is not installed. Please run setup.sh first.')
        sys.exit(1)
    except Exception as e:
        logger.error(f'CUDA is not available: {e}')
        sys.exit(1)


def allocate_gpu_memory(cp, memory_size_mb, logger):
    """GPUメモリの割り当て"""
    try:
        logger.info(f'Allocating {memory_size_mb}MB of GPU memory...')
        
        # メモリサイズをバイト単位に変換し、float32配列のサイズを計算
        # 1MB = 1024 * 1024 bytes, float32 = 4 bytes
        array_size = (memory_size_mb * 1024 * 1024) // 4
        
        # GPUメモリを割り当て
        gpu_array = cp.zeros(array_size, dtype=cp.float32)
        
        logger.info('GPU memory allocated successfully')
        return gpu_array
    except Exception as e:
        logger.error(f'Failed to allocate GPU memory: {e}')
        sys.exit(2)


def main():
    """メイン処理"""
    # ロギング設定
    logger = setup_logging()
    
    # 開始時刻のログ出力
    logger.info('GPU Sleep Script Started')
    
    # コマンドライン引数の解析
    args = parse_arguments()
    
    # logsディレクトリの作成
    ensure_logs_directory(logger)
    
    # CUDA利用可能性のチェック
    cp = check_cuda_availability(logger)
    
    # GPUメモリの割り当て
    gpu_array = allocate_gpu_memory(cp, args.memory_size, logger)
    
    # 指定時間スリープ
    logger.info(f'Sleeping for {args.duration} seconds...')
    time.sleep(args.duration)
    logger.info('Sleep completed')
    
    # メモリの解放
    logger.info('Releasing GPU memory...')
    del gpu_array
    cp.get_default_memory_pool().free_all_blocks()
    
    # 終了時刻のログ出力
    logger.info('GPU Sleep Script Completed')
    
    return 0


if __name__ == '__main__':
    sys.exit(main())
