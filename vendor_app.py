from fastapi import FastAPI, Request

app = FastAPI()

@app.get("/{path:path}")
@app.post("/{path:path}")
async def catch_all(path: str, request: Request):
    """
    Simulates a vendor API. 
    Returns the headers it received to prove the Gateway is working.
    """
    return {
        "status": "success",
        "message": "Hello from the External Vendor",
        "path_accessed": path,
        "received_headers": dict(request.headers)
    }
