FROM paddlecloud/paddleocr:2.6-cpu-latest

RUN python -m pip install paddlepaddle -i https://pypi.tuna.tsinghua.edu.cn/simple
RUN python -m pip install paddleocr
RUN python -c "from paddleocr import PaddleOCR; PaddleOCR(use_angle_cls=True, lang='korean').ocr('dummy.jpg', det=False, rec=False, cls=False)" || echo 'Dummy run for model cache complete'
RUN python -m pip install grpcio grpcio-tools
RUN python -m pip install opencv-python numpy

# protobuf 호환성 문제로 downgrade
RUN python -m pip install protobuf==3.20.3

ENV MODEL_DIR=/root/.paddleocr/whl

# 1. 영어 검출 모델 (Detection) 사전 설치
RUN mkdir -p ${MODEL_DIR}/det/en/en_PP-OCRv3_det_infer \
    && wget --no-check-certificate -O /tmp/en_det.tar https://paddleocr.bj.bcebos.com/PP-OCRv3/english/en_PP-OCRv3_det_infer.tar \
    && tar -xf /tmp/en_det.tar -C ${MODEL_DIR}/det/en/en_PP-OCRv3_det_infer/ \
    && rm /tmp/en_det.tar

# 2. 영어 인식 모델 (Recognition) 사전 설치
RUN mkdir -p ${MODEL_DIR}/rec/en/en_PP-OCRv4_rec_infer \
    && wget --no-check-certificate -O /tmp/en_rec.tar https://paddleocr.bj.bcebos.com/PP-OCRv4/english/en_PP-OCRv4_rec_infer.tar \
    && tar -xf /tmp/en_rec.tar -C ${MODEL_DIR}/rec/en/en_PP-OCRv4_rec_infer/ \
    && rm /tmp/en_rec.tar

# 작업 디렉토리
WORKDIR /app

# COPY . .
# COPY ocr.proto /app/ocr_server/ocr.proto

# # .proto -> python file
# RUN python -m grpc_tools.protoc -I. --python_out=./ocr_server --grpc_python_out=./ocr_server ocr.proto

# WORKDIR /app/ocr_server
# RUN python -m grpc_tools.protoc -I. --python_out=. --grpc_python_out=. ocr.proto

ENTRYPOINT ["/app/start.sh"]
CMD []

