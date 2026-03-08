//
//  MainViewController.swift
//  Pexels
//
//  Created by Altynbek Kenzhe on 15.02.2026.
//

import UIKit


class MainViewController: UIViewController {

    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var searchHistoryCollectionView: UICollectionView!
    @IBOutlet weak var imageCollectionView: UICollectionView!
    @IBOutlet weak var searchHistoryCollectionViewHeightConstraint: NSLayoutConstraint!
    
    var searchPhotosResponse: SearchPhotosResponse? {
        didSet {
            DispatchQueue.main.async {
                self.imageCollectionView.reloadData()
            }
        }
    }
    
    var isBatchUpdating = false
    
    var photos: [Photo] {
        return searchPhotosResponse?.photos ?? []
    }
    let savedSearchTextArray: String = "savedSearchTextArray"
    var searchTextArray: [String] = [] {
        didSet {
            searchHistoryCollectionView.reloadData()
            showSearchHistorySectionIfNeeded()
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        navigationItem.title = "Pexels"
        
        searchBar.delegate = self
        
        // Image CollectionView SETUP
        imageCollectionView.contentInset = UIEdgeInsets(top: 0, left: 4, bottom: 0, right: 4)
        imageCollectionView.register(UINib(nibName: PhotoCollectionViewCell.identifier, bundle: nil), forCellWithReuseIdentifier: PhotoCollectionViewCell.identifier)
        imageCollectionView.dataSource = self
        imageCollectionView.delegate = self
        imageCollectionView.refreshControl = UIRefreshControl()
        imageCollectionView.refreshControl!.addTarget(self, action: #selector(search), for: .valueChanged)
        
        // Search History CollectionView SETUP
        
        let flowLayout = searchHistoryCollectionView.collectionViewLayout as? UICollectionViewFlowLayout
        flowLayout?.estimatedItemSize = UICollectionViewFlowLayout.automaticSize
        
        searchHistoryCollectionView.register(UINib(nibName: SearchTextCollectionViewCell.identifier, bundle: nil), forCellWithReuseIdentifier: SearchTextCollectionViewCell.identifier)
        searchHistoryCollectionView.dataSource = self
        searchHistoryCollectionView.delegate = self
        
        searchTextArray = getSaveSearchTextArray()
    }
    
    @objc
    func search() {
        
        self.searchPhotosResponse = nil
        guard let searchText = searchBar.text else {
            print("Search bar text is nil")
            return
        }
        guard !searchText.isEmpty else {
            print("Search bar text is empty")
            return
        }
        
        // Save Searching Text
        save(searchText: searchText)
        
        let endpoint: String = "https://api.pexels.com/v1/search"
        guard var urlComponents = URLComponents(string: endpoint) else {
            print("Couldn't create URLComponents from the endpoint - \(endpoint)")
            return
        }
        
        let parameters = [
            URLQueryItem(name: "query", value: searchText),
            URLQueryItem(name: "per_page", value: "100")
        ]
        
        urlComponents.queryItems = parameters
        
        guard let url: URL = urlComponents.url else {
            print("URL is nil")
            return
        }
        
        var urlRequest: URLRequest = URLRequest(url: url)
        urlRequest.httpMethod = "GET"
//        urlRequest.httpMethod = "POST"
        
        let APIKey: String = "iskpT1apGF0RGbkOvRhImM9F7iTlTax62Amhba3ZWIRDOMtukrAOhts0"
        urlRequest.addValue(APIKey, forHTTPHeaderField: "Authorization")
        
//        let parameters: [String:Any] = [
//            "query": searchText,
//            "per_page": 10
//        ]
//        urlRequest.httpBody = try? JSONSerialization.data(withJSONObject: parameters)
        
        if imageCollectionView.refreshControl?.isRefreshing == false {
            imageCollectionView.refreshControl?.beginRefreshing()
        }
        
        let urlSession: URLSession = URLSession(configuration: .default)
        let dataTask: URLSessionDataTask = urlSession.dataTask(with: urlRequest, completionHandler: searchPhotosHandler)
        
        dataTask.resume()
        
    }
    
    func save(searchText: String) {
        var existingArray: [String] = getSaveSearchTextArray()
        existingArray.append(searchText)
        
        UserDefaults.standard.set(existingArray, forKey: savedSearchTextArray)
        
        searchTextArray = getUniqueSearchTextArray(array: existingArray)
        
    }
    
    func delete(indexPathItem: Int) {
        searchTextArray.remove(at: indexPathItem)
        
        UserDefaults.standard.set(searchTextArray, forKey: savedSearchTextArray)
    }
    
    func sortSearchTextArray(array: [String]) -> [String] {
        return array.reversed()
    }
    
    func getUniqueSearchTextArray(array: [String]) -> [String] {
        let sortedSearchTextArray: [String] = sortSearchTextArray(array: array)
        
        var uniqueSearchTextArray: [String] = []
        
        sortedSearchTextArray.forEach { searchText in
            if !uniqueSearchTextArray.contains(searchText) {
                uniqueSearchTextArray.append(searchText)
            }
        }
        return uniqueSearchTextArray
    }
    
    func getSaveSearchTextArray() -> [String] {
        let array: [String] = UserDefaults.standard.stringArray(forKey: savedSearchTextArray) ?? []
        return array
    }
    
    func searchPhotosHandler(data: Data?, urlResponse: URLResponse?, error: Error?) {
        print("Method searchPhotosHandler called")
        
        DispatchQueue.main.async {
            if self.imageCollectionView.refreshControl?.isRefreshing == true {
                self.imageCollectionView.refreshControl?.endRefreshing()
            }
        }
        
        if let error = error {
            print("Search Photos endpoint error - \(error.localizedDescription)")
        } else if let data = data {
            
            do {
//                let jsonObject = try JSONSerialization.jsonObject(with: data)
//                print("Search Photos endpoint object - \(jsonObject)")
                let searchPhotosResponse = try JSONDecoder().decode(SearchPhotosResponse.self, from: data)
                print("Search Photos endpoint searchPhotosResponse - \(searchPhotosResponse) ")
                self.searchPhotosResponse = searchPhotosResponse
            } catch let error {
                print("Search Photos endpoint serialization error - \(error.localizedDescription)")
            }
        }
        
        if let urlResponse = urlResponse, let urlResponse = urlResponse as? HTTPURLResponse {
            print("Search Photos endpoint status code - \(urlResponse.statusCode)")
        }
        
    }
    
    func showSearchHistorySectionIfNeeded() {
            
            // Проверяем, если количество элементов в массиве истории поиска больше 0 и текущая высота коллекции истории поиска не равна 60.
            if searchTextArray.count > 0 && self.searchHistoryCollectionViewHeightConstraint.constant != 60 {
                // Устанавливаем высоту коллекции истории поиска равной 60.
                self.searchHistoryCollectionViewHeightConstraint.constant = 60
                
                // Анимируем изменение высоты коллекции истории поиска.
                UIView.animate(withDuration: 0.3) {
                    // Применяем изменения макета, чтобы увидеть анимацию изменения высоты.
                    self.view.layoutIfNeeded()
                }
            }
            // Проверяем, если количество элементов в массиве истории поиска меньше 1 и текущая высота коллекции истории поиска не равна 0.
            else if searchTextArray.count < 1 && self.searchHistoryCollectionViewHeightConstraint.constant != 0 {
                // Устанавливаем высоту коллекции истории поиска равной 0.
                self.searchHistoryCollectionViewHeightConstraint.constant = 0
                
                // Анимируем изменение высоты коллекции истории поиска.
                UIView.animate(withDuration: 0.3) {
                    // Применяем изменения макета, чтобы увидеть анимацию изменения высоты.
                    self.view.layoutIfNeeded()
                }
            }
        }

    
}

extension MainViewController: UISearchBarDelegate {
    
    func searchBarTextDidBeginEditing(_ searchBar: UISearchBar) {
        searchBar.showsCancelButton = true
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
    
    func searchBarTextDidEndEditing(_ searchBar: UISearchBar) {
        searchBar.showsCancelButton = false
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
        search()
    }
}

extension MainViewController: UICollectionViewDataSource {
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        
        switch collectionView {
        case imageCollectionView:
            return photos.count
        case searchHistoryCollectionView:
            return searchTextArray.count
        default:
            return 0
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        switch collectionView {
        case imageCollectionView:
            
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: PhotoCollectionViewCell.identifier, for: indexPath) as! PhotoCollectionViewCell
            cell.setup(photo: self.photos[indexPath.item])
            return cell
            
        case searchHistoryCollectionView:
            
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: SearchTextCollectionViewCell.identifier, for: indexPath) as! SearchTextCollectionViewCell
            cell.set(title: searchTextArray[indexPath.item])
            cell.delegate = self
            return cell
            
        default:
            return UICollectionViewCell()
        }
    }

}

extension MainViewController: UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let flowLayout: UICollectionViewFlowLayout? = collectionViewLayout as? UICollectionViewFlowLayout
        let horizontalSpacing: CGFloat = (flowLayout?.minimumInteritemSpacing ?? 0) + collectionView.contentInset.left + collectionView.contentInset.right
        let width: CGFloat = (collectionView.frame.width - horizontalSpacing) / 2
        let height: CGFloat = width
        
        return CGSize(width: width, height: height)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        switch collectionView {
        case imageCollectionView:
            
            let photo = self.photos[indexPath.item]
            let url = photo.src.large2X
            
            let vc = ImageScrollViewController(imageURL: url)
            self.navigationController?.pushViewController(vc, animated: true)
            
        case searchHistoryCollectionView:
            let searchText = searchTextArray[indexPath.item]
            searchBar.text = searchText
            search()
        default:
            break
        }
        
    }
}

extension MainViewController: searchTextCollectionViewCellDelegate {
    func didTapRemoveButton(cell: SearchTextCollectionViewCell) {
        guard let indexPath = searchHistoryCollectionView.indexPath(for: cell) else {
            print("Error finding the indexPath of the cell")
            return
        }
        
        isBatchUpdating = true
        
        searchHistoryCollectionView.performBatchUpdates {
            delete(indexPathItem: indexPath.item)
            searchHistoryCollectionView.deleteItems(at: [indexPath])
        }
    }
}
