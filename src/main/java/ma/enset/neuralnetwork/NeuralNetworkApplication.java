package ma.enset.neuralnetwork;
import ma.enset.neuralnetwork.activation.Sigmoid;
import ma.enset.neuralnetwork.builder.NeuralNetworkBuilder;
import ma.enset.neuralnetwork.factory.LayerFactory;
import ma.enset.neuralnetwork.model.*;
import ma.enset.neuralnetwork.observer.Dashboard;
import org.springframework.boot.*;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;
@SpringBootApplication
public class NeuralNetworkApplication {
 public static void main(String[] args){SpringApplication.run(NeuralNetworkApplication.class,args);}
 @Bean CommandLineRunner demo(){
  return args->{LayerFactory f=new LayerFactory();
   NeuralNetwork n=new NeuralNetworkBuilder().addLayer(new InputLayer(3))
    .addLayer(f.createHiddenLayer(5,3,new Sigmoid()))
    .addLayer(f.createOutputLayer(2,5,new Sigmoid())).build();
   n.addObserver(new Dashboard()); n.fit(); n.train();
   System.out.println("Prediction: "+java.util.Arrays.toString(n.predict(new double[]{0.5,0.3,0.8})));
  };
 }
}
