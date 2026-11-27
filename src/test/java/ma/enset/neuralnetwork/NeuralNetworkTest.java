package ma.enset.neuralnetwork;
import ma.enset.neuralnetwork.activation.Sigmoid;
import ma.enset.neuralnetwork.builder.NeuralNetworkBuilder;
import ma.enset.neuralnetwork.factory.LayerFactory;
import ma.enset.neuralnetwork.model.*;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;
class NeuralNetworkTest {
 private NeuralNetwork create(){
  LayerFactory f=new LayerFactory();
  return new NeuralNetworkBuilder().addLayer(new InputLayer(3))
   .addLayer(f.createHiddenLayer(5,3,new Sigmoid()))
   .addLayer(f.createOutputLayer(2,5,new Sigmoid())).build();
 }
 @Test void startsInConstruction(){assertEquals("Construction",create().getState().name());}
 @Test void predictionBlockedBeforeTraining(){assertThrows(IllegalStateException.class,()->create().predict(new double[]{1,2,3}));}
 @Test void trainedNetworkPredictsTwoValues(){NeuralNetwork n=create();n.train();assertEquals(2,n.predict(new double[]{.1,.2,.3}).length);}
}
