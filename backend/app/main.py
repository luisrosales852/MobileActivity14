# Songs API with FastAPI (does the same job as app.js from activity 10)
# POST /login, and GET/POST/PUT/DELETE /songs (these need the token)
from fastapi import APIRouter, Depends, FastAPI, HTTPException, Request, status
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse

from app.database import execute, fetch_all, fetch_one
from app.schemas import LoginRequest, SongIn, SongOut, TokenResponse
from app.security import create_token, verificar_token, verify_password

app = FastAPI(title="Songs API")

# all routes in this router need a valid token (like verificarToken in app.js)
songs_router = APIRouter(prefix="/songs", dependencies=[Depends(verificar_token)])


# turns validation errors into one simple message the app can show
@app.exception_handler(RequestValidationError)
async def readable_validation_error(_request: Request, error: RequestValidationError) -> JSONResponse:
    first_error = error.errors()[0]
    field = first_error["loc"][-1]
    return JSONResponse(status_code=422, content={"detail": f"Invalid {field}: {first_error['msg']}."})


@app.post("/login", response_model=TokenResponse)
def login(credentials: LoginRequest):
    user = fetch_one(
        "select id, password_hash from usuarios where email = %s",
        (credentials.email,),
    )
    if user is None or not verify_password(credentials.password, user["password_hash"]):
        raise HTTPException(status.HTTP_401_UNAUTHORIZED, "The email or password is incorrect.")
    return {"token": create_token(user["id"])}


@songs_router.get("", response_model=list[SongOut])
def list_songs():
    return fetch_all("select id, title, artist, album, release_year from songs order by id")


@songs_router.post("", response_model=SongOut, status_code=status.HTTP_201_CREATED)
def create_song(song: SongIn):
    return fetch_one(
        """
        insert into songs (title, artist, album, release_year)
        values (%s, %s, %s, %s)
        returning id, title, artist, album, release_year
        """,
        (song.title, song.artist, song.album, song.release_year),
    )


@songs_router.put("/{song_id}", response_model=SongOut)
def update_song(song_id: int, song: SongIn):
    updated_song = fetch_one(
        """
        update songs
        set title = %s, artist = %s, album = %s, release_year = %s
        where id = %s
        returning id, title, artist, album, release_year
        """,
        (song.title, song.artist, song.album, song.release_year, song_id),
    )
    if updated_song is None:
        raise song_not_found()
    return updated_song


@songs_router.delete("/{song_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_song(song_id: int):
    deleted_rows = execute("delete from songs where id = %s", (song_id,))
    if deleted_rows == 0:
        raise song_not_found()


def song_not_found() -> HTTPException:
    return HTTPException(status.HTTP_404_NOT_FOUND, "That song no longer exists.")


app.include_router(songs_router)
