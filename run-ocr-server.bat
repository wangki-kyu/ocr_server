@echo off

REM protoc --proto_path="%cd%/../." --python_out=. --grpc_python_out=. ocr.proto
REM python -m grpc_tools.protoc --proto_path="%cd%/../." --python_out=. --grpc_python_out=. ocr.proto

REM docker build -t ocr_server -f ocr_server/Dockerfile .

REM 기존 컨테이너가 실행 중이면 강제 삭제
docker rm -f ocr_server

REM 긴 도커 명령어 입력. Windows 환경변수 %cd%를 사용하여 현재 경로를 마운트합니다.
REM -v "%cd%:/app" ^
REM --workdir "/app" ^

REM 현재 path /parking

copy ocr.proto ocr_server\ocr.proto

docker run ^
  --rm ^
  --name ocr_server ^
  -v "%cd%/ocr_server:/app" ^
  --workdir "/app" ^
  -p 50051:50051 ^
  --network ocr_server ^
  ocr_server