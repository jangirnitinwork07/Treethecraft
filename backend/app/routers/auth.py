from fastapi import APIRouter, Depends, HTTPException, status

from ..auth import create_access_token, require_admin, verify_admin_credentials
from ..schemas import AdminMe, LoginRequest, TokenResponse

router = APIRouter(prefix="/api/auth", tags=["auth"])


@router.post("/login", response_model=TokenResponse)
async def login(body: LoginRequest) -> TokenResponse:
    if not verify_admin_credentials(body.username, body.password):
        raise HTTPException(status.HTTP_401_UNAUTHORIZED, "Incorrect username or password")
    token, expires_in = create_access_token(body.username)
    return TokenResponse(access_token=token, expires_in=expires_in)


@router.get("/me", response_model=AdminMe)
async def me(username: str = Depends(require_admin)) -> AdminMe:
    return AdminMe(username=username)
