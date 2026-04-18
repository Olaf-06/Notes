//
//  ViewController.swift
//  Notes
//
//  Created by Anton Loginov on 30.03.2026.
//

import UIKit

class MainViewController: UIViewController {
    
    private let mainViewModel = MainViewModel()
    
    private lazy var tableView: UITableView = {
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.dataSource = self
        $0.register(CellView.self, forCellReuseIdentifier: CellView.reuseId)
        $0.separatorStyle = .none
        $0.dataSource = self
        return $0
    }(UITableView(frame: view.frame, style: .grouped))
    
    override func viewDidLoad() {
        super.viewDidLoad()

        self.title = "Задачи"
        self.navigationController?.navigationBar.prefersLargeTitles = true
        self.navigationItem.largeTitleDisplayMode = .always
        
        mainViewModel.onDataUpdated = { [weak self] in
            self?.tableView.reloadData()
        }
        
        mainViewModel.onError = { [weak self] error in
            self?.showAlert(err: error)
        }
        
        mainViewModel.firstFetchTodos()
        mainViewModel.loadData()
    }
    
    
    func showAlert(err: ModelError) {
        var message: String
        
        switch err {
            
        case .failingCreatingNote:
            message = "Не удалось создать заметку"
        case .failingCreatingNotes:
            message = "Не удалось создать заметки"
        case .failingFetchingNotes:
            message = "Не удалось найти заметки"
        case .failingUpdatingNote:
            message = "Не удалось обновить заметку"
        case .failingDeletingNote:
            message = "Не удалось удалить заметку"
        case .failingDownloadingNote:
            message = "Не удалось скачать заметки"
        }
        
        let alert = UIAlertController(title: "Ошибка", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        alert.present(alert, animated: true)
    }
    
    func goToTaskVC(title: String){
        self.navigationController?.pushViewController(TaskViewController(title: title), animated: true)
    }
    
    func setupConstraints() {
        
    }
}

extension MainViewController : UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        mainViewModel.countOfNotes()
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CellView.reuseId, for: indexPath) as? CellView
        cell?.setupCell(note: mainViewModel.notes[indexPath.row])
        cell?.selectionStyle = .none
        cell?.onButtonTab = { [weak self] id, bool in
            if let id = id { self?.mainViewModel.updateNote(with: id, isCompleted: bool) }
        }
        return cell ?? UITableViewCell()
    }
}

