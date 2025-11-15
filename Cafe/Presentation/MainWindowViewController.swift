//
//  MainWindowViewController.swift
//  Cafe
//
//  Created by Антон Абалуев on 12.11.2025.
//


import Foundation
import Supabase
import UIKit

struct Profile: Codable {
    let id: Int
    let email: String
    let name: String
}


struct Product: Codable {
    let id: Int
    let price: Double
    let name: String
}

final class MainWindowViewController: UIViewController {
    
    
    func fetchLaravelUsers() async {
        print("fetching laravel users")
        let url = URL(string: "http://localhost:8001/products")! // ← Use localhost here
        print(url)
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Error: \(error)")
                return
            }
            
            if let httpResponse = response as? HTTPURLResponse {
                print("Status code: \(httpResponse.statusCode)")
            }
            var displayText = ""
            if let data = data {
                
                do {
                    // Декодируем данные в массив продуктов
                           let products = try JSONDecoder().decode([Product].self, from: data)
                           
                           for product in products {
                               displayText += "ID: \(product.id) \nName: \(product.name) \nPrice: \(product.price)\n\n"
                               print("ID: \(product.id), Name: \(product.name), Price: \(product.price)")
                           }
                            } catch {
                                print("JSON parsing error: \(error)")
                            }
                
               
                
                // Обновляем UI на главном потоке
                DispatchQueue.main.async {
                    self.textView.text = displayText
                }
                print("Data received: \(String(data: data, encoding: .utf8) ?? "Unable to parse")")
            }
        }
        task.resume() // ← Don't forget to call resume()!
    }
    
    
    // MARK: - Fetch Users
    func fetchAllUsers() async {
        do {
            // Получаем всех пользователей
            let response: PostgrestResponse<[Profile]> = try await supabase
                .from("users_swift")
                .select()
                .execute()
            
            let users = response.value
            
            // Создаём строку для отображения
            var displayText = ""
            for user in users {
                displayText += "User ID: \(user.id)\nEmail: \(user.email)\nName: \(user.name)\n\n"
            }
            
            // Обновляем UI на главном потоке
            DispatchQueue.main.async {
                self.textView.text = displayText
            }
            
        } catch {
            DispatchQueue.main.async {
                self.textView.text = "Error fetching users: \(error)"
            }
        }
    }
    
    // MARK: - IBOutlet
    @IBOutlet weak var textView: UITextView!
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Вызываем функцию для загрузки пользователей
        Task {
          //  await fetchAllUsers()
          // res=
            await fetchLaravelUsers()
        }
    }
        
}
