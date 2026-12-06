from fastapi import FastAPI, File, UploadFile, HTTPException
from fastapi.middleware.cors import CORSMiddleware
import tempfile
import os
import requests

app = FastAPI()

# السماح لتطبيق Flutter بالاتصال
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.post("/correct")
async def correct_recitation(file: UploadFile = File(...)):
    # 1. حفظ الملف الصوتي مؤقتاً
    with tempfile.NamedTemporaryFile(delete=False, suffix=".wav") as tmp:
        content = await file.read()
        tmp.write(content)
        tmp_path = tmp.name

    try:
        # 2. إرسال الملف إلى محرك quran-muaalem (الذي يجب أن يعمل على المنفذ 8000)
        with open(tmp_path, "rb") as f:
            response = requests.post(
                "http://127.0.0.1:8000/correct-recitation", # 👈 تم تصحيح المنفذ هنا
                files={"audio": f}
            )
        
        result = response.json()
        return result

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
    finally:
        os.unlink(tmp_path)

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8080)
