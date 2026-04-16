from fastapi import FastAPI, Depends
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy import create_engine, Column, Integer, String
from sqlalchemy.orm import declarative_base, sessionmaker, Session
from urllib.parse import quote_plus
# ----------------------------------
# DATABASE CONNECTION
# ----------------------------------
# Handle special characters in password (root@123)
password = quote_plus("1234")
DATABASE_URL = f"mysql+pymysql://root:{password}@localhost/kupaldb"
engine = create_engine(DATABASE_URL)
SessionLocal = sessionmaker(
autocommit=False,
autoflush=False,
bind=engine
)
Base = declarative_base()
# ----------------------------------
# DATABASE MODEL (Match MySQL table)
# ----------------------------------
class User(Base):
    __tablename__ = "users"
    idno = Column(Integer, primary_key=True, index=True)
    name = Column(String(100))
    gender = Column(String(100))
# ----------------------------------
# FASTAPI APP
# ----------------------------------
app = FastAPI()
# ✅ CORS MIDDLEWARE (REQUIRED FOR FLUTTER WEB)
app.add_middleware(
CORSMiddleware,
allow_origins=["*"], # Allow all origins (for development only)
allow_credentials=True,
allow_methods=["*"],
allow_headers=["*"],
)

# ----------------------------------
# DATABASE SESSION DEPENDENCY
# ----------------------------------
def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
# ----------------------------------
# ROUTES
# ----------------------------------
# Root test route
@app.get("/")
def read_root(db: Session = Depends(get_db)):
    users = db.query(User).all()
    return {
    "status": "Connected to MySQL",
    "total_users": len(users),
    "data": users
}
# Get all users
@app.get("/users")
def get_users_list(db: Session = Depends(get_db)):
    users = db.query(User).all()
    return users