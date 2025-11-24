from typing import Dict, List, Optional
import jsonlines as js


class DeliveryCalculator:
    """Улучшенный калькулятор доставки"""
    
    weights_dict = {
        30: 'price_30kg',
        20: 'price_20kg', 
        10: 'price_10kg',
        5: 'price_5kg',
        1: 'price_1kg',
    }
    
    def __init__(self, destination: str, weight: int):
        self.weight = weight
        self.offers = self._search_all_offers(destination)
        self._prepare_offers()
    
    def _search_all_offers(self, destination: str) -> List[Dict]:
        """Ищет предложения по городу и субъекту"""
        offers = []
        # Исправленный путь с sort_logic
        with js.open("/app/app/business_logic/sort_logic/major_express_data.jsonlines") as dataset:
            for offer in dataset:
                if (offer['destination'] == destination or 
                    offer['destination_tk'].split('(')[0] == destination):
                    offers.append(offer.copy())
        return offers
    
    def _prepare_offers(self):
        """Подготавливает офферы - рассчитывает цену для нужного веса"""
        weight_key = self._get_weight_key()
        
        for offer in self.offers:
            offer['calculated_price'] = offer['prices'][weight_key]
            offer['avg_duration'] = (float(offer['duration_min']) + float(offer['duration_max'])) / 2
            offer['price_per_day'] = offer['calculated_price'] / offer['avg_duration'] if offer['avg_duration'] > 0 else 0
    
    def _get_weight_key(self) -> str:
        """Определяет ключ веса для поиска цены"""
        weight_num = int(self.weight)
        for key, element in self.weights_dict.items():
            if weight_num >= key:
                return element
        return 'price_1kg'
    
    def get_cheapest(self) -> List[Dict]:
        """Самые дешевые варианты"""
        return sorted(self.offers, key=lambda x: x['calculated_price'])
    
    def get_fastest(self) -> List[Dict]:
        """Самые быстрые варианты"""
        return sorted(self.offers, key=lambda x: x['avg_duration'])
    
    def get_optimal(self) -> List[Dict]:
        """Оптимальные по соотношению цена/время"""
        return sorted(self.offers, key=lambda x: x['price_per_day'])
    
    def get_by_tariff_type(self) -> Dict[str, List[Dict]]:
        """Группировка по типам тарифов"""
        result = {}
        for offer in self.offers:
            tariff = offer['tariff']
            if tariff not in result:
                result[tariff] = []
            result[tariff].append(offer)
        
        # Сортируем внутри каждой группы по цене
        for tariff in result:
            result[tariff] = sorted(result[tariff], key=lambda x: x['calculated_price'])
        
        return result