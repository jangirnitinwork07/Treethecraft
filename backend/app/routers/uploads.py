from fastapi import APIRouter, Depends, File, UploadFile, status

from ..auth import require_admin
from ..schemas import UploadResponse
from ..storage import get_storage, read_image_upload

router = APIRouter(prefix="/api/uploads", tags=["uploads"])


@router.post(
    "/painting-image",
    response_model=UploadResponse,
    status_code=status.HTTP_201_CREATED,
    dependencies=[Depends(require_admin)],
)
async def upload_painting_image(file: UploadFile = File(...)) -> UploadResponse:
    data, ext = await read_image_upload(file)
    url = await get_storage().save(data, ext, folder="paintings")
    return UploadResponse(url=url)


@router.post("/reference-image", response_model=UploadResponse, status_code=status.HTTP_201_CREATED)
async def upload_reference_image(file: UploadFile = File(...)) -> UploadResponse:
    """Public: buyers attach a reference image to a commission request."""
    data, ext = await read_image_upload(file)
    url = await get_storage().save(data, ext, folder="references")
    return UploadResponse(url=url)
