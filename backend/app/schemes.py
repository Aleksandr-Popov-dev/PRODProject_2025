from pydantic import BaseModel, Field, validator
from typing import Optional 
from enum import Enum

class DeliveryModType(str, Enum):
    """возможные способы доставки"""
    EXPRESS = "Express"
    PVZ = "Pvz"
    COURIER = "courier"
    NONE = None


class DeliveryCalculateRequest(BaseModel):
    city: str
    weight: float
    delivery_mod: Optional[str] = None  # Разрешить None

    @validator('city')
    def city_must_be_valid(cls, v):
        if not v.replace(' ', '').isalpha():
            raise ValueError('Город должен содержать только буквы и пробелы')
        return v.title()

    @validator('weight')
    def weight_must_be_reasonable(cls, v):
        # максимальный вес в data set
        if v > 30:
            raise ValueError('Вес не может превышать 30 кг')
        return v