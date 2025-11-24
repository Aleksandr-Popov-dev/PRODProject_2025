from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import ValidationError
from schemes import DeliveryCalculateRequest
from business_logic.feature import DeliveryCalculator

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/get_data_delivery")
async def get_data_delivery(city: str, weight: float, delivery_mod: str):
    """
    strategy: cheapest | fastest | optimal | all
    """
    try:
        validated_data = DeliveryCalculateRequest(
            city=city,
            weight=weight,
            delivery_mod=None
        )
        
        calculator = DeliveryCalculator(validated_data.city, validated_data.weight)
        
        if delivery_mod == "cheapest":
            result = calculator.get_cheapest()
        elif delivery_mod == "fastest":
            result = calculator.get_fastest() 
        elif delivery_mod == "optimal":
            result = calculator.get_optimal()
        else:  # all
            result = {
                "cheapest": calculator.get_cheapest()[:3],
                "fastest": calculator.get_fastest()[:3],
                "optimal": calculator.get_optimal()[:3],
                #"delivery_mod": calculator.get_by_tariff_type()
            }
        
        return {
            #"city": city,
            #"weight": weight,
            #"strategy": delivery_mod,
            "results": result,
            "total_offers": len(calculator.offers)
        }
        
    except ValidationError as e:
        raise HTTPException(status_code=422, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Internal server error: {str(e)}")


if __name__ == "__main__":
    import uvicorn

    uvicorn.run(
        app, 
        host="0.0.0.0", 
        port=8000,
        #ssl_keyfile="./ssl/privkey.pem",
        #ssl_certfile="./ssl/fullchain.pem"
    )