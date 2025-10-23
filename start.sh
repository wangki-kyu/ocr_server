#!/bin/bash
# 1. gRPC Python 코드 생성
echo "gRPC Python 코드 생성 시작..."
python -m grpc_tools.protoc -I. --python_out=. --grpc_python_out=. ocr.proto

# 코드 생성 실패 시 컨테이너 종료
if [ $? -ne 0 ]; then
    echo "ERROR: gRPC 코드 생성 실패. 컨테이너 종료."
    exit 1
fi

# 2. 서버 실행
echo "ocr_server.py 서버 실행..."
# 'exec'를 사용하면 쉘 프로세스를 파이썬 프로세스로 대체하여 PID 1을 유지합니다.
python ocr_server.py