# shape of the json that comes in and goes out
# pydantic checks it and FastAPI answers 422 if something is wrong
from pydantic import BaseModel, ConfigDict, Field


class LoginRequest(BaseModel):
    email: str = Field(min_length=1, max_length=100)
    password: str = Field(min_length=1)


class TokenResponse(BaseModel):
    token: str


# what the app sends to create or update a song
class SongIn(BaseModel):
    model_config = ConfigDict(str_strip_whitespace=True)  # removes extra spaces

    title: str = Field(min_length=1, max_length=200)
    artist: str = Field(min_length=1, max_length=200)
    album: str = Field(default="", max_length=200)
    release_year: int = Field(ge=1900, le=2100)


# a saved song (same fields + the id)
class SongOut(SongIn):
    id: int
