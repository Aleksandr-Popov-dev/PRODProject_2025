//
//  APIService.swift
//  IOS_Client
//
//  Created by Popov Alexsandr on 23.11.2025.
//

import Foundation

class APIService {
    
    private let baseURL = "https://team-35-alpha-bd8o2u72.hack.prodcontest.ru:8000"
    
    func getTariffs(city: String, weight: String, delivery_mod: String) async throws -> [String: [TariffStruct]] {
        var components = URLComponents(string: "\(baseURL)/get_data_delivery")!
        
        components.queryItems = [
            URLQueryItem(name: "city", value: city),
            URLQueryItem(name: "weight", value: weight),
            URLQueryItem(name: "delivery_mod", value: delivery_mod)
        ]
        
        guard let url = components.url else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        print(response)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }
        
        
        do {
            let resResponse = try JSONDecoder().decode(ResResponse.self, from: data)
            let tariffsResponse = resResponse.results
            

            if tariffsResponse.cheapest == nil || tariffsResponse.fastest == nil || tariffsResponse.optimal == nil {
                throw NSError(domain: "Не смогли найти ваш город :( , пожалуйста введите другой", code: 400)
            } else {
                let cheapestTariffs = tariffsResponse.cheapest?.map { offer in
                    TariffStruct(
                        price: offer.calculated_price,
                        travel_time: "\(offer.duration_max)",
                        company: offer.company_tk,
                        tariff: offer.tariff
                    )
                } ?? []
                
                let fastestTariffs = tariffsResponse.fastest?.map { offer in
                    TariffStruct(
                        price: offer.calculated_price,
                        travel_time: "\(offer.duration_max)",
                        company: offer.company_tk,
                        tariff: offer.tariff
                    )
                } ?? []
                
                let optimalTariffs = tariffsResponse.optimal?.map { offer in
                    TariffStruct(
                        price: offer.calculated_price,
                        travel_time: "\(offer.duration_max)",
                        company: offer.company_tk,
                        tariff: offer.tariff
                    )
                } ?? []
                
                return [
                    "cheapest": cheapestTariffs,
                    "fastest": fastestTariffs,
                    "optimal": optimalTariffs
                ]
            }
            
        } catch let decodingError as DecodingError {
            throw decodingError
        }
    }
}

