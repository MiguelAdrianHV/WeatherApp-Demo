//
//  WeatherView.swift
//  WeatherApp
//
//  Created by Miguel Hernandez on 12/29/25.
//

import SwiftUI
import UIKit

struct WeatherView: View {
    @State var searchLocation = LocationSearchManager()
    @State var weather: ResponseBody?
    @FocusState private var isFocused: Bool
    var weatherManager = WeatherManager()
    @State var weatherImage: String = "clearWeather"
    
    
    var body: some View {
        ZStack(alignment: .leading) {
            VStack {
                SearchBar(text: $searchLocation.query, placeholder: "Search City")
                    .padding(.horizontal)
                    .focused($isFocused)
                if searchLocation.results.isEmpty {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(weather?.name ?? "")
                            .bold().font(.title)
                        
                        Text("Today, \(Date().formatted(.dateTime.month().day().hour().minute()))")
                            .fontWeight(.light)
                        
                        Spacer()
                        
                        VStack(){
                            HStack {
                                VStack(spacing: 20) {
                                    switch(weather?.weather[0].main ?? "") {
                                    case "Clear":
                                        Image(systemName: "sun.max")
                                            .font(.system(size: 40))
                                            .onAppear {
                                                weatherImage = "clearWeather"
                                            }
                                    case "Clouds":
                                        Image(systemName: "cloud")
                                            .font(.system(size: 40))
                                            .onAppear {
                                                weatherImage = "cloudWeather"
                                            }
                                    case "Rain":
                                        Image(systemName: "cloud.rain")
                                            .font(.system(size: 40))
                                            .onAppear {
                                                weatherImage = "rainWeather"
                                            }
                                    case "Snow":
                                        Image(systemName: "cloud.snow")
                                            .font(.system(size: 40))
                                            .onAppear {
                                                weatherImage = "snowWeather"
                                            }
                                    case "Mist", "Fog":
                                        
                                        Image(systemName: "cloud.fog")
                                            .font(.system(size: 40))
                                            .onAppear {
                                                weatherImage = "fogWeather"
                                            }
                                    default:
                                        Image(systemName: "questionmark.app")
                                            .font(.system(size: 40))
                                            .onAppear {
                                                weatherImage = "unknownWeather"
                                            }
                                    }
                                    Text(weather?.weather[0].main ?? "")
                                }
                                
                                Spacer()
                                
                                Text((weather?.main.feelsLike.roundDouble() ?? "") + "°")
                                    .font(.system(size: 40))
                                    .fontWeight(.bold)
                                    .padding()
                            }
                            
                            Spacer()
                            
                            
                            Image(weatherImage)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 270)
                            
                            Spacer()
                            
                        }
                        .frame(maxWidth: .infinity)
                        
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .onTapGesture {
                        isFocused = false
                    }
                    
                    VStack {
                        Spacer()
                        VStack(alignment: .leading, spacing: 20) {
                            Text("Weather now")
                                .bold().padding(.bottom)
                            HStack {
                                WeatherRow(logo: "thermometer", name: "Min temp", value: ((weather?.main.tempMin.roundDouble() ?? "") + "°"))
                                Spacer()
                                WeatherRow(logo: "thermometer", name: "Max temp", value: ((weather?.main.tempMax.roundDouble() ?? "") + "°"))
                            }
                            HStack {
                                WeatherRow(logo: "wind", name: "Wind speed", value: ((weather?.wind.speed.roundDouble() ?? "") + "m/s"))
                                Spacer()
                                WeatherRow(logo: "humidity", name: "Humidity", value: ((weather?.main.humidity.roundDouble() ?? "") + "%"))
                            }
                            .padding(.bottom, 20)
                        }
                        .ignoresSafeArea()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .foregroundStyle(Color(#colorLiteral(red: 0.1960784346, green: 0.3411764801, blue: 0.1019607857, alpha: 1)))
                        .background(.white)
                        .cornerRadius(20, corners: [.topLeft, .topRight])
                        .offset(y:15)
                        
                    }
                } else {
                    List(searchLocation.results) { result in
                        Button(action: {
                            searchLocation.results.removeAll()
                            Task {
                                do {
                                    weather = try await
                                    weatherManager.getCurrentCityWeather(city: result.title)
                                } catch {
                                    print("Error getting weather: \(error)")
                                }
                            }
                        }, label:  {
                            VStack (alignment: .leading, content: {
                                Text(result.title)
                                Text(result.subtitle)
                            })
                        })
                        .foregroundStyle(Color.white)
                        .task {
                            
                        }
                        .onTapGesture {
                            isFocused = false
                        }
                    }
                    .scrollContentBackground(.hidden)
                    .background(Color(#colorLiteral(red: 0.1960784346, green: 0.3411764801, blue: 0.1019607857, alpha: 1)))
                    
                }
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            
        }
        .edgesIgnoringSafeArea(.bottom)
        .background(Color(#colorLiteral(red: 0.1960784346, green: 0.3411764801, blue: 0.1019607857, alpha: 1)))
        .preferredColorScheme(ColorScheme.dark)
    }
}

#Preview {
    WeatherView(weather: previewWeather)
}
