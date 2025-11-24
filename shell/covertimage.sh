#!/bin/bash

#
# 1.인자 검사 1개일때와 3개 일때 확인
# 2.인자 저장
# 3.변환 함수 만들기
# 4.폴더 일때
# 5.파일 일때

# --- 1. 유효성 검사 및 인자 처리 ---

# 인자가 1개 (경로만) 또는 3개 (경로, 넓이, 높이)인지 확인
if [ "$#" -ne 1 ] && [ "$#" -ne 3 ]; then
    echo "사용법: $0 <폴더 경로 또는 파일 경로> [넓이 높이]"
    echo "  - 1개 인자: 경로만 지정 (원본 크기 유지)"
    echo "  - 3개 인자: 경로와 함께 **넓이**와 **높이** 지정 (예: $0 ./images 600 800)"
    echo "변환 기능: ImageMagick의 magick 명령어를 사용하여 PNG 형식으로 변환합니다."
    exit 1
fi

# 인자 저장
INPUT_PATH="$1"
RESIZE_OPTION="" # 크기 조절 옵션을 저장할 변수

# 3개 인자일 때 넓이/높이 저장 및 magick 명령어 옵션 설정
if [ "$#" -eq 3 ]; then
    WIDTH="$2"
    HEIGHT="$3"
    
    # 높이와 넓이가 숫자인지 간단하게 검사
    if ! [[ "$WIDTH" =~ ^[0-9]+$ ]] || ! [[ "$HEIGHT" =~ ^[0-9]+$ ]]; then
        echo "오류: 넓이와 높이는 양의 정수여야 합니다."
        exit 1
    fi

    # magick의 resize 옵션 형식: [넓이]x[높이]!
    RESIZE_OPTION="-resize ${WIDTH}x${HEIGHT}!" 
    
    echo "크기 조절 활성화: ${WIDTH}x${HEIGHT} 픽셀로 변환됩니다."
fi


# --- 2. 변환 함수 정의 (magick 사용) ---

# 파일 하나를 PNG로 변환하는 핵심 함수
convert_file() {
    local input_file="$1"
    local output_file="$2"
    
    echo "변환 중: $(basename "$input_file") -> $(basename "$output_file")"

    # magick 명령어로 변환 (기존 convert 명령과 동일한 인자 구조)
    magick "$input_file" $RESIZE_OPTION "$output_file"
    
    if [ $? -ne 0 ]; then
        echo "오류 발생: $input_file 변환 실패."
    fi
}


# --- 3. 입력 인자 타입별 처리 로직 ---

# A) 입력이 **폴더**인 경우
if [ -d "$INPUT_PATH" ]; then
    
    SOURCE_DIR="$INPUT_PATH"
    TARGET_DIR="${SOURCE_DIR}/result"
    
    echo "--- 폴더 일괄 변환 시작: $SOURCE_DIR ---"
    
    # 결과 폴더 생성
    if [ ! -d "$TARGET_DIR" ]; then
        mkdir -p "$TARGET_DIR"
        echo "결과 폴더 생성: $TARGET_DIR"
    fi
    
    # 폴더 안의 일반 파일만 찾아서 반복 처리
    find "$SOURCE_DIR" -maxdepth 1 -type f | while read -r input_file; do
        
        filename=$(basename -- "$input_file")
        filename_no_ext="${filename%.*}"
        
        output_file="${TARGET_DIR}/${filename_no_ext}.png"
        
        # 변환 함수 호출 (magick 사용)
        convert_file "$input_file" "$output_file"

    done
    
    echo "--- 폴더 내 모든 이미지 변환 및 저장 완료. ---"

# B) 입력이 **일반 파일**인 경우
elif [ -f "$INPUT_PATH" ]; then
    
    input_file="$INPUT_PATH"
    
    DIR_NAME=$(dirname "$input_file")
    filename=$(basename -- "$input_file")
    filename_no_ext="${filename%.*}"
    
    output_file="${DIR_NAME}/${filename_no_ext}.png"
    
    echo "--- 개별 파일 변환 시작: $input_file ---"
    
    # 변환 함수 호출 (magick 사용)
    convert_file "$input_file" "$output_file"

    echo "--- 개별 파일 변환 및 저장 완료: $output_file ---"

# C) 폴더도 파일도 아닌 경우
else
    echo "오류: '$INPUT_PATH'는 유효한 폴더나 파일이 아닙니다. 경로를 확인해주세요."
    exit 1
fi