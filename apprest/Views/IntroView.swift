//
//  IntroView.swift
//  apprest
//
//  Created by Charly PG on 25/06/25.
//

import SwiftUI

struct IntroView: View {
    @State private var isActive = false
    
    var body: some View {
        ZStack {
            Color(.systemBackground)
                .edgesIgnoringSafeArea(.all)
            
            VStack {
                Image(uiImage: UIImage(named: "MFlogo")!)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200, height: 200)

                
                Text("Restaurante y entrega a domicilio")
                    .font(.largeTitle)
                    .fontWeight(.regular)
                    .multilineTextAlignment(.center)
                    .padding(.top, 20)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation {
                    isActive = true
                }
            }
        }
        .fullScreenCover(isPresented: $isActive) {
            LoginView()
        }
    }
}

struct IntroView_Previews: PreviewProvider {
    static var previews: some View {
        IntroView()
    }
}
