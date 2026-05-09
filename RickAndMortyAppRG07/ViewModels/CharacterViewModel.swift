//
//  CharacterViewModel.swift
//  RickAndMortyAppRG07
//
//  Created by Reginald Grant on 5/6/26.
//



import Foundation
import Combine

@MainActor
class CharacterViewModel: ObservableObject {
    
    @Published var characters: [RMCharacter] = []
    @Published var searchText: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String = ""
    
    
    // connecting a class with another class (instance)
    private let apiService:RMAPIService = RMAPIService()
    
    private var currentPage:Int = 1
    private var totalPages:Int = 1
    
    private func loadPage(page:Int, appendResults:Bool) async {
        
        isLoading = true
        errorMessage = ""
        
        var nameFilter:String? = nil
        if searchText.isEmpty == false{
            nameFilter = searchText
        }
        
        do{
            // JSON DATA HERE PARSED INTO A MODEL
            let response:RMResponse = try await apiService.fetchCharacter(page: page, name: nameFilter)
            
            totalPages = response.info.pages
            
            if appendResults == true{
                
                characters.append(contentsOf: response.results)
                
            }else{
                characters = response.results
            }
            
            
        }catch let apiError as RMAPIError{
            switch apiError {
            case .noResults:
                characters = []
                errorMessage = "No Characters found"
                totalPages = 1
            default:
                errorMessage = "Network error. try again"
            }
        }catch{
            errorMessage = "Network error"
        }
        
        isLoading = false
    }
    
    func loadFirstPage() async {
        currentPage = 1
        totalPages = 1
        characters = []
        errorMessage = ""
        
        await loadPage(page: currentPage, appendResults: false)
    }
    
    func loadNextPage() async {
        if isLoading == true{
            return
        }
        
        if currentPage >= totalPages {
            return
        }
        
        currentPage = currentPage + 1
        
        await loadPage(page: currentPage, appendResults: true)
    }
    func canLoadMore() -> Bool{
        return currentPage < totalPages
    }
    
    }

