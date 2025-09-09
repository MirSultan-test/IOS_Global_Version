import Foundation
import SPIndicator
protocol ChunkSendingDelegate: AnyObject {
    func chunkSendingDidComplete()
    func chunkSendingDidFailWithError(_ error: Error)
}

class ChunkSendingManager {
    weak var delegate: ChunkSendingDelegate?
    private var dataChunks: [Data] = []
    private var currentIndex = 0
    private let outputStream: OutputStream
    
    init(outputStream: OutputStream) {
        self.outputStream = outputStream
    }
    
    func sendChunks(_ chunks: [Data]) {
        dataChunks = chunks
        currentIndex = 0
        sendNextChunk()
    }
    
    private func sendNextChunk() {
        guard currentIndex < dataChunks.count else {
            delegate?.chunkSendingDidComplete()
            return
        }
        
        let chunkData = dataChunks[currentIndex]
        let chunkSize = chunkData.count
        var bytesWritten = 0
        
        
        chunkData.withUnsafeBytes { bufferPointer in
            if let pointer = bufferPointer.baseAddress?.assumingMemoryBound(to: UInt8.self) {
                while bytesWritten < chunkSize {
                    let bytesToWrite = chunkSize - bytesWritten
                    let result = outputStream.write(pointer + bytesWritten, maxLength: bytesToWrite)
                    
                    if result > 0 {
                        bytesWritten += result
                    } else if result < 0 {
                        delegate?.chunkSendingDidFailWithError(outputStream.streamError ?? NSError(domain: "OutputStreamErrorDomain", code: -1, userInfo: nil))
                        return
                    } else {
                        print("Length \(result)")
                    }
                }
            }
        }
        
        currentIndex += 1
        sendNextChunk()
    }
}
