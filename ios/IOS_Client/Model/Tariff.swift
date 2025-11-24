//
//  Tariff.swift
//  IOS_Client
//
//  Created by Popov Alexsandr on 23.11.2025.
//

import Foundation

//struct TariffStruct: Codable, Hashable {
//    let price: String
//    let travel_time: String
//    let company: String
//    let tariff: String
//}
//
//struct TariffsResponse: Codable {
//    let cheapest: [TariffStruct]?
//    let fastest: [TariffStruct]?
//    let optimal: [TariffStruct]?
//}
//
//struct ResResponse: Codable {
//    let result: TariffsResponse
//    let total_offers: Int
//}


// Модель для цен
struct Prices: Codable, Hashable {
    let price_30kg: Double
    let price_20kg: Double
    let price_10kg: Double
    let price_5kg: Double
    let price_1kg: Double
}

// Модель для предложения
struct Offer: Codable, Hashable {
    let departure: String
    let destination: String
    let destination_tk: String
    let update_date: String
    let company_tk: String
    let tariff: String
    let duration_min: String
    let duration_max: String
    let prices: Prices
    let calculated_price: Double
    let avg_duration: Double
    let price_per_day: Double
}

// Модель для ответа
struct TariffsResponse: Codable {
    let cheapest: [Offer]?
    let fastest: [Offer]?
    let optimal: [Offer]?
    
}

// Главная структура ответа
struct ResResponse: Codable {
    let results: TariffsResponse
    let total_offers: Int
}

struct TariffStruct: Codable, Hashable {
    let price: Double
    let travel_time: String
    let company: String
    let tariff: String
}
