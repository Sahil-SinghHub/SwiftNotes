//
//  AIService.swift
//  VidSage
//
//  Created on 2026-02-03
//

import Foundation
import Combine

enum AIInsightTab: String, CaseIterable {
    case theory = "Theory"
    case formulas = "Formulas"
    case examples = "Examples"
    case askAI = "Ask AI"
    
    var icon: String {
        switch self {
        case .theory: return "book.fill"
        case .formulas: return "function"
        case .examples: return "lightbulb.fill"
        case .askAI: return "brain.head.profile"
        }
    }
}

struct AIMessage: Identifiable {
    let id = UUID()
    let content: String
    let isUser: Bool
    let timestamp: Date
}

class AIService: ObservableObject {
    @Published var isProcessing = false
    @Published var theoryContent: String = ""
    @Published var formulaContent: String = ""
    @Published var exampleContent: String = ""
    @Published var chatMessages: [AIMessage] = []
    @Published var currentQuery: String = ""
    
    private let ollamaBaseURL = "http://localhost:11434"
    private var cancellables = Set<AnyCancellable>()
    
    // Process video and extract insights using Ollama
    func processVideo(url: URL) {
        isProcessing = true
        
        // Simulate video processing with FFmpeg (actual implementation would extract frames)
        DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + 2) { [weak self] in
            self?.extractInsightsFromVideo(url: url)
        }
    }
    
    private func extractInsightsFromVideo(url: URL) {
        // In a real implementation, this would:
        // 1. Use FFmpeg to extract frames
        // 2. Use Ollama with vision models to analyze frames
        // 3. Generate theory, formulas, and examples
        
        // For now, we'll use Ollama to generate sample insights
        generateTheory(topic: "based on video content")
        generateFormulas(topic: "based on video content")
        generateExamples(topic: "based on video content")
    }
    
    func generateTheory(topic: String) {
        let prompt = """
        Provide a concise theoretical explanation about \(topic). 
        Keep it educational and well-structured with key concepts.
        """
        
        queryOllama(prompt: prompt) { [weak self] response in
            DispatchQueue.main.async {
                self?.theoryContent = response
                self?.isProcessing = false
            }
        }
    }
    
    func generateFormulas(topic: String) {
        let prompt = """
        List and explain the key formulas related to \(topic).
        Format each formula clearly with its variables explained.
        """
        
        queryOllama(prompt: prompt) { [weak self] response in
            DispatchQueue.main.async {
                self?.formulaContent = response
            }
        }
    }
    
    func generateExamples(topic: String) {
        let prompt = """
        Provide 2-3 practical examples related to \(topic).
        Make them clear and educational.
        """
        
        queryOllama(prompt: prompt) { [weak self] response in
            DispatchQueue.main.async {
                self?.exampleContent = response
            }
        }
    }
    
    func sendChatMessage(_ message: String) {
        let userMessage = AIMessage(content: message, isUser: true, timestamp: Date())
        chatMessages.append(userMessage)
        currentQuery = ""
        
        let prompt = """
        You are an educational AI assistant helping students learn.
        Student question: \(message)
        Provide a clear, helpful, and educational response.
        """
        
        queryOllama(prompt: prompt) { [weak self] response in
            DispatchQueue.main.async {
                let aiMessage = AIMessage(content: response, isUser: false, timestamp: Date())
                self?.chatMessages.append(aiMessage)
            }
        }
    }
    
    private func queryOllama(prompt: String, completion: @escaping (String) -> Void) {
        guard let url = URL(string: "\(ollamaBaseURL)/api/generate") else {
            completion("Error: Invalid URL")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "model": "llama2",
            "prompt": prompt,
            "stream": false
        ]
        
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Ollama error: \(error.localizedDescription)")
                completion("Error connecting to AI service. Make sure Ollama is running.")
                return
            }
            
            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let responseText = json["response"] as? String else {
                completion("Error: Could not parse response")
                return
            }
            
            completion(responseText)
        }.resume()
    }
    
    func startOllamaService() {
        // Note: Ollama must be running on your Mac (host machine)
        // When testing on iOS Simulator, Ollama runs on the Mac and is accessible via localhost
        // To start Ollama manually, run in Terminal:
        // /opt/homebrew/bin/brew services start ollama
        
        #if os(macOS)
        // Only available on macOS
        let task = Process()
        task.launchPath = "/opt/homebrew/bin/brew"
        task.arguments = ["services", "start", "ollama"]
        
        do {
            try task.run()
        } catch {
            print("Failed to start Ollama: \(error)")
        }
        #else
        print("Note: Ollama should be running on your Mac. iOS Simulator connects to localhost.")
        print("To start Ollama, run in Terminal: brew services start ollama")
        #endif
    }
}
