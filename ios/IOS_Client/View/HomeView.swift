//
//  HomeView.swift
//  IOS-Client
//
//  Created by Popov Alexsandr on 22.11.2025.
//
import SwiftUI

struct HomeView: View {
    
    @State private var destination = ""
    @State private var weight: String = ""
    
    @State private var selectedDeliveryTypeIndex: Int? = nil
    @State private var selectadDeliveryType: String = ""
    
    @State private var selectedTariff: TariffStruct? = nil
    @State private var selectedTariffType: String? = nil
    
    @State private var selectedCategoryIndex: Int? = nil
    @State private var selectedCategoryTitle: String = ""
    
    let service = APIService()
    
    @State private var tariffsData: [String: [TariffStruct]] = [:]
    
    @State private var showAlert: Bool = false
    @State private var errorMessage: String = ""
    
    
    var body: some View {
        NavigationStack {
            ScrollView {
                ZStack {
                    Color.white
                        .frame(maxHeight: .infinity)
                    header()
                }
                VStack {
                    deliveryInf()
                        .padding(.vertical)
                    if !tariffsData.isEmpty {
                        tariffVariation()
                        tariffsList()
                    }
                }
                .background(Color.background)
            }
            if tariffsData.isEmpty {
                calculateTariffButton()
            }
        }
    }
    
    @ViewBuilder
    private func header() -> some View {
        VStack {
            Text("Оформление доставки")
                .font(.system(size: 14))
                .padding(.bottom)
            HStack {
                VStack(alignment: .leading) {
                    Text("Способ получения")
                        .font(.system(size: 13))
                        .foregroundStyle(.black)
                    if destination.isEmpty {
                        NavigationLink {
                            FindDestinationView(destination: $destination)
                        } label: {
                            HStack {
                                Image("house")
                                    .frame(width: 20, height: 16)
                                Text("Выберите город")
                                    .font(.system(size: 20))
                                Image(systemName: "chevron.up")
                            }
                            .foregroundStyle(.gray)
                        }
                    } else {
                        NavigationLink {
                            FindDestinationView(destination: $destination)
                        } label: {
                            HStack(alignment: .center) {
                                Text("Для адреса: ")
                                    .font(Font.system(size: 16)).bold()
                                    .foregroundStyle(.black)
                                    .accessibilityIdentifier("destinationTextField")
                                HStack {
                                    Image("house")
                                        .frame(width: 20, height: 16)
                                    Text(destination)
                                    Image(systemName: "chevron.up")
                                }
                                .foregroundStyle(.gray)
                                .font(.system(size: 14))
                            }
                            Spacer()
                        }
                    }
                }
                Spacer()
            }
        }
        .padding()
        .background(
            Color.white
                .ignoresSafeArea(edges: .all)
        )
    }
    
    
    @ViewBuilder
    private func deliveryInf() -> some View {
        VStack(alignment: .leading) {
            Text("Параметры груза")
                .font(.system(size: 20)).fontWeight(.semibold)
                .padding(.bottom)
            Text("Тариф")
                .font(.system(size: 14))
            
            HStack(alignment: .top, spacing: 10) {
                
                chooseDeliveryType(title: "Пункт выдачи", icon: "group", index: 1)
                    .accessibilityIdentifier("deliveryType1")
                chooseDeliveryType(title: "Экспресс", icon: "fire", index: 2)
                    .accessibilityIdentifier("deliveryType2")
                chooseDeliveryType(title: "Курьером", icon: "boxes", index: 3)
                    .accessibilityIdentifier("deliveryType3")
            }
            
            weightSelection()
                .accessibilityIdentifier("weightSelection")
                .padding(.top)
        }
        .padding()
        .background {
            RoundedRectangle(cornerRadius: 13)
                .fill(.white)
        }
        .padding(.horizontal, 8)
    }
    
    @ViewBuilder
    func chooseDeliveryType(title: String, icon: String, index: Int) -> some View {
        Button {
            switch title {
            case "Пункт выдачи": selectadDeliveryType = "Pvz"
            case "Экспресс": selectadDeliveryType = "Express"
            case "Курьером": selectadDeliveryType = "courier"
            default:
                selectadDeliveryType = ""
            }
            
            withAnimation(.easeInOut(duration: 0.5)) {
               if selectedDeliveryTypeIndex == index {
                   
                   selectedDeliveryTypeIndex = nil
                   selectadDeliveryType = ""
                   
               } else {
                   selectedDeliveryTypeIndex = index
               }
           }
        } label: {
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.background)
                    .overlay (
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(selectedDeliveryTypeIndex == index ? Color.black : Color.clear, lineWidth: 2)
                        )
                    .frame(width: 110, height: 93)


                VStack(alignment: .leading, spacing: 10) {
                    Text(title)
                        .font(.system(size: 12))
                    HStack {
                        Image(selectedDeliveryTypeIndex == index ? "\(icon).fill" : icon)
                            .font(.largeTitle)
                            .offset(x: selectedDeliveryTypeIndex == index ? 0 : 50)
                            
                    }
                        
                }
                .foregroundStyle(selectedDeliveryTypeIndex == index ? .mainGreen : .gray)
                .padding(.vertical)
                .padding(.horizontal, 8)
            }
            .padding(1)
        }
    }
    
    @ViewBuilder
    private func weightSelection() -> some View {
        VStack(alignment: .leading) {
            Text("Вес")
                .font(.system(size: 14))
            HStack {
                TextField("Введите вес", text: $weight)
                    .padding(8)
                    .accessibilityIdentifier("weightTextField")
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.background)
                    )
                    .onChange(of: weight) { _, _ in
                        if Float(weight) == nil && weight.last != "." && weight.first != "-" {
                            weight = String(weight.dropLast())
                        }
                    }
                Button {
                    modifyWeight(value: -1)
                } label: {
                    ZStack(alignment: .center) {
                        RoundedRectangle(cornerRadius: 10)
                            .frame(width: 56, height: 36)
                            .foregroundStyle(.mainBlue)
                        Image(systemName: "minus")
                            .foregroundStyle(.white)
                            .font(Font.system(size: 26)).bold()
                    }
                }
                .accessibilityIdentifier("decreaseWeightButton")
                Button {
                    modifyWeight(value: 1)
                } label: {
                    ZStack(alignment: .center) {
                        RoundedRectangle(cornerRadius: 10)
                            .frame(width: 56, height: 36)
                            .foregroundStyle(.mainGreen)
                        Image(systemName: "plus")
                            .foregroundStyle(.white)
                            .font(Font.system(size: 26)).bold()
                    }
                }
                .accessibilityIdentifier("increaseWeightButton")
            }
        }
    }
    
    
    private func modifyWeight(value: Float) {
        let floatWeight = Float(weight) ?? 0.0
        if floatWeight + value > 0.0 {
            let currentNumber = floatWeight
            let newNumber = currentNumber + value
            weight = String(newNumber)
        }
        
    }

    
    @ViewBuilder
    private func tariffVariation() -> some View {
        ScrollView(.horizontal) {
            HStack(spacing: 10) {
                
                let tariffsInCategory = tariffsData[selectedCategoryTitle] ?? []
                let sampleTariff = tariffsInCategory.first
                
                chooseCategory(title: "Медиум",
                               company: "major",
                               price: "\(sampleTariff?.price ?? 0)",
                               time: "\(sampleTariff?.travel_time ?? "0")",
                               index: 1)
                chooseCategory(title: "Лучшая цена",
                               company: "major",
                               price: "\(sampleTariff?.price ?? 0)",
                               time: "\(sampleTariff?.travel_time ?? "0")",
                               index: 2)
                chooseCategory(title: "Самый быстрый",
                               company: "major",
                               price: "\(sampleTariff?.price ?? 0)",
                               time: "\(sampleTariff?.travel_time ?? "0")",
                               index: 3)
            }
        }
        .padding(8)
        .background {
            Rectangle()
                .fill(.white)
        }
    }
    
    @ViewBuilder
    func chooseCategory(title: String, company: String, price: String, time: String, index: Int) -> some View {
        Button {
            switch title {
            case "Медиум": selectedCategoryTitle = "optimal"
            case "Лучшая цена": selectedCategoryTitle = "cheapest"
            case "Самый быстрый": selectedCategoryTitle = "fastest"
            default:
                selectedCategoryTitle = ""
            }
            withAnimation(.spring) {
               if selectedCategoryIndex == index {

                   selectedCategoryIndex = nil
                   selectedCategoryTitle = ""
               } else {
                   selectedCategoryIndex = index
               }
           }
        } label: {
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 21)
                    .fill(Color.background)
                    .overlay (
                        RoundedRectangle(cornerRadius: 21)
                            .stroke(selectedCategoryIndex == index ? Color.black : Color.clear, lineWidth: 2)
                        )
                    .frame(width: selectedCategoryIndex == index ? 174 : 137, height: 78)
                    
                    
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 12))
                        .padding(.top, 10)
                        .foregroundStyle(selectedCategoryIndex == index ? .mainGreen : .gray)
                    Text(company)
                        .font(.system(size: 12))
                        .foregroundStyle(.black)
                    HStack(alignment: .top, spacing: 8) {
                        Text("~\(price)₽,")
                            .font(.system(size: 12))
                            .foregroundStyle(.black)
                    Text("~\(time) дней")
                            .font(.system(size: 12))
                            .foregroundStyle(.black)
                    }
                        
                }
                .padding(.leading, 18)
                if selectedCategoryIndex == index {
                    HStack {
                       Spacer()
                       VStack {
                           Image(systemName: "inset.filled.circle")
                               .foregroundColor(.mainGreen)
                               .frame(width: 16, height: 16)
                               .padding(.top, 12)
                               .padding(.trailing, 16)
                               .transition(.scale.combined(with: .opacity))
                       }
                   }
                }
            }
            .padding(1)
        }
    }
    
    @ViewBuilder
    private func calculateTariffButton() -> some View {
        Button {
            Task {
                do {
                    let result = try await service.getTariffs(city: destination, weight: weight, delivery_mod: selectedCategoryTitle)
                    tariffsData = result
                } catch {
                    errorMessage = "Ошибка загрузки данных"
                    showAlert.toggle()
                }
            }
        } label: {
            ZStack(alignment: .center) {
                RoundedRectangle(cornerRadius: 10)
                    .frame(width: 377, height: 44)
                    .foregroundStyle(destination.isEmpty || weight.isEmpty ? .mainBlue.opacity(0.7) : .mainBlue)
                Text("Рассчитать цену")
                    .font(.system(size: 20))
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .padding()
                
            }
                
        }
        .alert("Ошибка", isPresented: $showAlert) {
            Button("OK", role: .cancel) {
                showAlert = false
            }
        } message: {
            Text(errorMessage)
        }
        .disabled(destination.isEmpty || weight.isEmpty)
        .accessibilityIdentifier("calculateTariffButton")
    }
    
    @ViewBuilder
    private func tariffsList() -> some View {
        VStack(alignment: .leading) {
            HStack {
                Text("Все варианты")
                    .font(.system(size: 14)).fontWeight(.semibold)
                Spacer()
                Button {
                    destination = ""
                    weight = ""
                    tariffsData.removeAll()
                } label: {
                    Text("Сбросить")
                        .foregroundStyle(.white)
                        .padding(8)
                        .font(.system(size: 14)).fontWeight(.semibold)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .foregroundStyle(.mainBlue)
                        )
                }
            }
            .padding(.bottom)
            
            if selectedCategoryTitle != "" {
                tariffsForeach(category: selectedCategoryTitle)
            } else {
                ForEach(Array(tariffsData.keys), id:\.self) { category in
                    tariffsForeach(category: category)
                }
            }
        }
        .padding()
        .background {
            Rectangle()
                .fill(.white)
        }
    }
    
    @ViewBuilder
    private func tariffsForeach(category: String) -> some View {
        if let tariffs = tariffsData[category] {
            ForEach(tariffs, id: \.self) { tariff in
                Button {
                    selectedTariff = tariff
                    print(selectedTariff!.price)
                } label: {
                    HStack {
                        ZStack(alignment: .center) {
                            RoundedRectangle(cornerRadius: 9)
                                .frame(width: 41, height: 41)
                            Text("M")
                                .foregroundStyle(.white)
                                .font(.largeTitle).bold()
                        }
                        Text(tariff.company)
                            .padding(.leading, 26)
                            .font(.system(size: 12))
                        
                        Spacer()
                        
                        Text("~\( formatPrice(price: tariff.price))₽,")
                            .padding(.trailing, 16)
                            .font(.system(size: 12))
                        Text("~\(tariff.travel_time) дней")
                            .padding(.trailing, 10)
                            .font(.system(size: 12))
                    }
                    .foregroundStyle(.black)
                }
            }
        }
    }
    
    func formatPrice(price: Double) -> String {
        return price.truncatingRemainder(dividingBy: 1) == 0 ?
               String(format: "%.0f", price) :
               String(format: "%.2f", price)
    }
}

#Preview {
    HomeView()
}


