# passwords (bcrypt) and tokens (JWT)
import os
from datetime import datetime, timedelta, timezone

import bcrypt
import jwt
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

JWT_SECRET = os.environ["JWT_SECRET"]
JWT_ISSUER = os.environ.get("JWT_ISSUER", "songs-api")
JWT_EXPIRES_MINUTES = int(os.environ.get("JWT_EXPIRES_MINUTES", "15"))
JWT_ALGORITHM = "HS256"
BCRYPT_MAX_BYTES = 72

# reads the "Authorization: Bearer <token>" header
# auto_error=False so we can send our own error message
bearer_scheme = HTTPBearer(auto_error=False)


# checks the password against the hash in the usuarios table
def verify_password(password: str, password_hash: str) -> bool:
    password_bytes = password.encode()
    if len(password_bytes) > BCRYPT_MAX_BYTES:  # bcrypt max is 72 bytes
        return False
    return bcrypt.checkpw(password_bytes, password_hash.encode())


# makes the token with the user id and when it expires
def create_token(user_id: int) -> str:
    expires_at = datetime.now(timezone.utc) + timedelta(minutes=JWT_EXPIRES_MINUTES)
    claims = {"sub": str(user_id), "iss": JWT_ISSUER, "exp": expires_at}
    return jwt.encode(claims, JWT_SECRET, algorithm=JWT_ALGORITHM)


# same as verificarToken in app.js: 401 if the token is missing, wrong or expired
def verificar_token(credentials: HTTPAuthorizationCredentials | None = Depends(bearer_scheme)) -> dict:
    if credentials is None:
        raise HTTPException(status.HTTP_401_UNAUTHORIZED, "Token required. Log in first.")
    try:
        return jwt.decode(
            credentials.credentials,
            JWT_SECRET,
            algorithms=[JWT_ALGORITHM],
            issuer=JWT_ISSUER,
        )
    except jwt.ExpiredSignatureError:
        raise HTTPException(status.HTTP_401_UNAUTHORIZED, "Your session expired, please log in again.")
    except jwt.InvalidTokenError:
        raise HTTPException(status.HTTP_401_UNAUTHORIZED, "Invalid token.")
