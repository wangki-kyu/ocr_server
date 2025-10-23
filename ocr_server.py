import grpc
from concurrent import futures
import time
from paddleocr import PaddleOCR
import cv2
import numpy as np

import ocr_pb2
import ocr_pb2_grpc

DET_MODEL_PATH = '/root/.paddleocr/whl/det/en/en_PP-OCRv3_det_infer'
REC_MODEL_PATH = '/root/.paddleocr/whl/rec/en/en_PP-OCRv4_rec_infer'

ocr_engine = PaddleOCR(
    lang="en"
)

class OCRServicer(ocr_pb2_grpc.OCRServiceServicer): 
    def RecognizeImage(self, request, context): 
        # 1. 요청 메시지에서 이미ㅣ 바이트 데이터 추출
        image_bytes = request.image_bytes
        
        # 2. 바이트 데이터를 Numpy 배열로 변환
        # Buffer를 Numpy 배열로 로드
        nparr = np.frombuffer(image_bytes, np.uint8)
        
        # 3. OpenCV를 사용하여 이미지 디코딩
        img_np = cv2.imdecode(nparr, cv2.IMREAD_COLOR)
        
        if img_np is None:
                # 디코딩 실패 처리
                context.set_details('이미지 바이트 디코딩에 실패했습니다.')
                context.set_code(grpc.StatusCode.INVALID_ARGUMENT)
                return ocr_pb2.OCRResponse(license_plates="")
        
        # 4. OCR 실행 (수정된 로직)
        combined_text = self.run_ocr_and_combine_np(img_np, ocr_engine)
        
        # 5. 응답 메시지 생성 및 반환
        return ocr_pb2.OCRResponse(license_plates=combined_text) 
        
    def run_ocr_and_combine_np(self, img_np, ocr_engine):
        combined_text = ""
        try:
            # OCR 실행: Numpy 배열(img_np)을 직접 입력으로 전달
            result = ocr_engine.ocr(img_np, det=True, rec=True)

            if result and result[0] is not None:
                for line in result[0]:
                    text = line[1][0]
                    # 공백 제거 후 텍스트 결합
                    combined_text += text.replace(" ", "")
            
            return combined_text

        except Exception as e:
            # 실제 서비스에서는 로깅 시스템을 사용해야 합니다.
            print(f"OCR 처리 중 오류 발생: {e}")
            # 오류 발생 시 빈 문자열 또는 특정 오류 코드를 반환할 수 있습니다.
            return f"Error: {e}"

        
def serve():
    # 1. ThreadPoolExecutor를 사용하여 gRPC 서버 생성
    # max_workers는 동시에 처리 가능한 요청 수입니다.
    server = grpc.server(futures.ThreadPoolExecutor(max_workers=3))
    
    # 2. 구현한 Servicer를 서버에 등록
    ocr_pb2_grpc.add_OCRServiceServicer_to_server(OCRServicer(), server)
    
    # 3. 포트 설정 및 서버 시작
    # '[::]:50051'은 모든 IPv4/IPv6 인터페이스의 50051 포트로 바인딩한다는 의미입니다.
    server.add_insecure_port('[::]:50051')
    server.start()
    
    print("🚀 gRPC OCR Server가 50051 포트에서 실행 중입니다...")
    
    try:
        # 서버를 계속 실행 상태로 유지
        # KeyboardInterrupt가 발생할 때까지 무한정 대기합니다.
        while True:
            time.sleep(86400) # 하루 동안 대기
    except KeyboardInterrupt:
        print("서버를 종료합니다.")
        server.stop(0)

if __name__ == '__main__':
    serve()        