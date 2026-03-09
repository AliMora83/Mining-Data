from flask_sqlalchemy import SQLAlchemy
from datetime import datetime

db = SQLAlchemy()

class CatalystComposition(db.Model):
    __tablename__ = 'catalyst_compositions'
    id = db.Column(db.Integer, primary_key=True)
    serial_number = db.Column(db.String(100), unique=True, nullable=False)
    make = db.Column(db.String(100))
    model = db.Column(db.String(100))
    platinum = db.Column(db.Float, default=0.0)  # grams
    palladium = db.Column(db.Float, default=0.0) # grams
    rhodium = db.Column(db.Float, default=0.0)   # grams
    description = db.Column(db.Text)
    created_at = db.Column(db.DateTime, default=datetime.utcnow)

class PGMPrice(db.Model):
    __tablename__ = 'pgm_prices'
    id = db.Column(db.Integer, primary_key=True)
    metal = db.Column(db.String(50), nullable=False) # Platinum, Palladium, Rhodium
    price_usd_per_oz = db.Column(db.Float, nullable=False)
    currency = db.Column(db.String(10), default='USD')
    timestamp = db.Column(db.DateTime, default=datetime.utcnow)

class ResearchPaper(db.Model):
    __tablename__ = 'research_papers'
    id = db.Column(db.Integer, primary_key=True)
    title = db.Column(db.String(500), nullable=False)
    authors = db.Column(db.Text)
    doi = db.Column(db.String(100), unique=True)
    url = db.Column(db.String(500))
    published_date = db.Column(db.String(100))
    abstract = db.Column(db.Text)
    file_path = db.Column(db.String(500))
    created_at = db.Column(db.DateTime, default=datetime.utcnow)

class AIAnalysis(db.Model):
    __tablename__ = 'ai_analyses'
    id = db.Column(db.Integer, primary_key=True)
    research_paper_id = db.Column(db.Integer, db.ForeignKey('research_papers.id'), nullable=False)
    model_version = db.Column(db.String(100))
    analysis_results = db.Column(db.Text)
    confidence_score = db.Column(db.Float)
    created_at = db.Column(db.DateTime, default=datetime.utcnow)
